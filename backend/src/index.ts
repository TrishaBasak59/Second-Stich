import express, { NextFunction, Request, Response } from 'express';
import { createApp } from './createApp';
import { connectDatabase } from './config/database';
import { ensureSeedData } from './utils/seedData';

let initPromise: Promise<void> | null = null;

function ensureInitialized(): Promise<void> {
  if (!initPromise) {
    initPromise = (async () => {
      await connectDatabase();
      await ensureSeedData();
    })().catch((error) => {
      initPromise = null;
      throw error;
    });
  }
  return initPromise;
}

const app = express();

// Lazily connect to MongoDB and ensure seed data once per serverless cold start.
app.use('/api', async (_req: Request, _res: Response, next: NextFunction) => {
  try {
    await ensureInitialized();
    next();
  } catch (error) {
    next(error);
  }
});

app.use(createApp());

export default app;
