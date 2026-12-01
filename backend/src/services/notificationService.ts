import fs from 'fs';
import admin from 'firebase-admin';
import { Types } from 'mongoose';
import { env } from '../config/env';
import { Notification, NotificationType } from '../models/Notification';
import { User } from '../models/User';

let firebaseInitialized = false;

function ensureFirebaseAdmin(): boolean {
  if (firebaseInitialized) return true;
  if (!env.firebase.isConfigured) return false;

  try {
    let credential: admin.credential.Credential;
    if (env.firebase.serviceAccountPath && fs.existsSync(env.firebase.serviceAccountPath)) {
      const raw = JSON.parse(fs.readFileSync(env.firebase.serviceAccountPath, 'utf-8'));
      credential = admin.credential.cert(raw);
    } else if (env.firebase.serviceAccountJson) {
      const raw = JSON.parse(env.firebase.serviceAccountJson);
      credential = admin.credential.cert(raw);
    } else {
      credential = admin.credential.cert({
        projectId: env.firebase.projectId,
        clientEmail: env.firebase.clientEmail,
        privateKey: env.firebase.privateKey,
      });
    }

    if (admin.apps.length === 0) {
      admin.initializeApp({ credential });
    }
    firebaseInitialized = true;
    return true;
  } catch (err) {
    console.warn('Firebase Admin initialization skipped:', (err as Error).message);
    return false;
  }
}

export async function createAndDispatchNotification(params: {
  userId: string | Types.ObjectId;
  title: string;
  body: string;
  type: NotificationType;
  referenceId?: string;
}): Promise<void> {
  await Notification.create({
    user: params.userId,
    title: params.title,
    body: params.body,
    type: params.type,
    referenceId: params.referenceId,
  });

  if (!ensureFirebaseAdmin()) {
    return;
  }

  try {
    const user = await User.findById(params.userId).select('fcmTokens').lean();
    if (!user?.fcmTokens?.length) return;

    await admin.messaging().sendEachForMulticast({
      tokens: user.fcmTokens,
      notification: {
        title: params.title,
        body: params.body,
      },
      data: {
        type: params.type,
        ...(params.referenceId ? { referenceId: params.referenceId } : {}),
      },
    });
  } catch (err) {
    console.warn('FCM dispatch failed:', (err as Error).message);
  }
}
