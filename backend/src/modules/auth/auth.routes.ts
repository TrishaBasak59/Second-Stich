import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import { Router } from 'express';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { authenticate } from '../../middleware/auth';
import { User } from '../../models/User';
import { createAndDispatchNotification } from '../../services/notificationService';
import {
  hashToken,
  signAccessToken,
  signRefreshToken,
  verifyRefreshToken,
} from '../../services/tokenService';
import { asyncHandler } from '../../utils/asyncHandler';
import {
  forgotPasswordSchema,
  loginSchema,
  refreshSchema,
  registerSchema,
  resetPasswordSchema,
  verifyOtpSchema,
} from '../../validators/authValidators';

export const authRouter = Router();

function sanitizeUser(user: {
  _id: unknown;
  fullName: string;
  email: string;
  phone?: string;
  avatarUrl?: string;
  role: string;
  createdAt?: Date;
}) {
  return {
    id: String(user._id),
    fullName: user.fullName,
    email: user.email,
    phone: user.phone || '',
    avatarUrl: user.avatarUrl || '',
    role: user.role,
    createdAt: user.createdAt,
  };
}

authRouter.post(
  '/register',
  validateBody(registerSchema),
  asyncHandler(async (req, res) => {
    const { fullName, email, phone, password } = req.body;

    const existing = await User.findOne({ email });
    if (existing) {
      throw new AppError('An account with this email already exists', 409, 'EMAIL_EXISTS');
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const user = await User.create({
      fullName,
      email,
      phone,
      passwordHash,
      role: 'customer',
    });

    const payload = { userId: String(user._id), role: user.role, email: user.email };
    const accessToken = signAccessToken(payload);
    const refreshToken = signRefreshToken(payload);

    user.refreshTokenHashes = [hashToken(refreshToken)];
    await user.save();

    await createAndDispatchNotification({
      userId: user._id,
      title: 'Welcome to SecondStitch',
      body: 'Give your clothes a second life. Explore curated rentals and expert garment care.',
      type: 'account',
    });

    res.status(201).json({
      success: true,
      data: {
        user: sanitizeUser(user),
        accessToken,
        refreshToken,
      },
    });
  })
);

authRouter.post(
  '/login',
  validateBody(loginSchema),
  asyncHandler(async (req, res) => {
    const { email, password } = req.body;
    const user = await User.findOne({ email }).select('+passwordHash +refreshTokenHashes');
    if (!user || !user.isActive) {
      throw new AppError('Invalid email or password', 401, 'INVALID_CREDENTIALS');
    }

    const isValid = await bcrypt.compare(password, user.passwordHash);
    if (!isValid) {
      throw new AppError('Invalid email or password', 401, 'INVALID_CREDENTIALS');
    }

    const payload = { userId: String(user._id), role: user.role, email: user.email };
    const accessToken = signAccessToken(payload);
    const refreshToken = signRefreshToken(payload);

    const tokenHash = hashToken(refreshToken);
    user.refreshTokenHashes = [...(user.refreshTokenHashes || []).slice(-4), tokenHash];
    await user.save();

    res.json({
      success: true,
      data: {
        user: sanitizeUser(user),
        accessToken,
        refreshToken,
      },
    });
  })
);

authRouter.post(
  '/refresh',
  validateBody(refreshSchema),
  asyncHandler(async (req, res) => {
    const { refreshToken } = req.body;
    let decoded;
    try {
      decoded = verifyRefreshToken(refreshToken);
    } catch {
      throw new AppError('Invalid or expired refresh token', 401, 'INVALID_REFRESH_TOKEN');
    }

    const user = await User.findById(decoded.userId).select('+refreshTokenHashes');
    if (!user || !user.isActive) {
      throw new AppError('Account not found', 401, 'UNAUTHORIZED');
    }

    const incomingHash = hashToken(refreshToken);
    if (!user.refreshTokenHashes.includes(incomingHash)) {
      throw new AppError('Refresh token has been revoked', 401, 'TOKEN_REVOKED');
    }

    const payload = { userId: String(user._id), role: user.role, email: user.email };
    const nextAccessToken = signAccessToken(payload);
    const nextRefreshToken = signRefreshToken(payload);

    user.refreshTokenHashes = [
      ...user.refreshTokenHashes.filter((h) => h !== incomingHash).slice(-4),
      hashToken(nextRefreshToken),
    ];
    await user.save();

    res.json({
      success: true,
      data: {
        accessToken: nextAccessToken,
        refreshToken: nextRefreshToken,
      },
    });
  })
);

authRouter.post(
  '/logout',
  authenticate,
  asyncHandler(async (req, res) => {
    const refreshToken = typeof req.body?.refreshToken === 'string' ? req.body.refreshToken : '';
    const user = await User.findById(req.user!.userId).select('+refreshTokenHashes');
    if (user) {
      if (refreshToken) {
        const targetHash = hashToken(refreshToken);
        user.refreshTokenHashes = user.refreshTokenHashes.filter((h) => h !== targetHash);
      } else {
        user.refreshTokenHashes = [];
      }
      await user.save();
    }

    res.json({ success: true, message: 'Logged out successfully' });
  })
);

authRouter.post(
  '/forgot-password',
  validateBody(forgotPasswordSchema),
  asyncHandler(async (req, res) => {
    const { email } = req.body;
    const user = await User.findOne({ email }).select('+resetOtpHash +resetOtpExpiresAt');

    let devOtp: string | undefined;
    if (user) {
      const otp = String(crypto.randomInt(100000, 999999));
      user.resetOtpHash = hashToken(otp);
      user.resetOtpExpiresAt = new Date(Date.now() + 15 * 60 * 1000);
      await user.save();
      if (process.env.NODE_ENV !== 'production') {
        devOtp = otp;
      }
    }

    res.json({
      success: true,
      message: 'If an account matches that email, a 6-digit verification code has been issued.',
      ...(devOtp ? { devOtpPreview: devOtp } : {}),
    });
  })
);

authRouter.post(
  '/verify-otp',
  validateBody(verifyOtpSchema),
  asyncHandler(async (req, res) => {
    const { email, otp } = req.body;
    const user = await User.findOne({ email }).select('+resetOtpHash +resetOtpExpiresAt');
    if (
      !user ||
      !user.resetOtpHash ||
      !user.resetOtpExpiresAt ||
      user.resetOtpExpiresAt.getTime() < Date.now() ||
      user.resetOtpHash !== hashToken(otp)
    ) {
      throw new AppError('Invalid or expired verification code', 400, 'INVALID_OTP');
    }

    res.json({ success: true, message: 'Verification code confirmed' });
  })
);

authRouter.post(
  '/reset-password',
  validateBody(resetPasswordSchema),
  asyncHandler(async (req, res) => {
    const { email, otp, newPassword } = req.body;
    const user = await User.findOne({ email }).select(
      '+resetOtpHash +resetOtpExpiresAt +passwordHash +refreshTokenHashes'
    );
    if (
      !user ||
      !user.resetOtpHash ||
      !user.resetOtpExpiresAt ||
      user.resetOtpExpiresAt.getTime() < Date.now() ||
      user.resetOtpHash !== hashToken(otp)
    ) {
      throw new AppError('Invalid or expired verification code', 400, 'INVALID_OTP');
    }

    user.passwordHash = await bcrypt.hash(newPassword, 12);
    user.resetOtpHash = undefined;
    user.resetOtpExpiresAt = undefined;
    user.refreshTokenHashes = [];
    await user.save();

    res.json({ success: true, message: 'Password updated. Please sign in with your new password.' });
  })
);
