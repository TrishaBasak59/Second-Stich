import bcrypt from 'bcryptjs';
import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { User } from '../../models/User';
import { imageUploadMiddleware, storeUploadedImage } from '../../services/storageService';
import { asyncHandler } from '../../utils/asyncHandler';
import {
  changePasswordSchema,
  registerFcmTokenSchema,
  updateProfileSchema,
} from '../../validators/userValidators';

export const usersRouter = Router();

usersRouter.use(authenticate);

usersRouter.get(
  '/me',
  asyncHandler(async (req, res) => {
    const user = await User.findById(req.user!.userId).lean();
    if (!user) {
      throw new AppError('User not found', 404, 'USER_NOT_FOUND');
    }
    res.json({
      success: true,
      data: {
        id: String(user._id),
        fullName: user.fullName,
        email: user.email,
        phone: user.phone || '',
        avatarUrl: user.avatarUrl || '',
        role: user.role,
        createdAt: user.createdAt,
      },
    });
  })
);

usersRouter.put(
  '/me',
  validateBody(updateProfileSchema),
  asyncHandler(async (req, res) => {
    const { fullName, phone, avatarUrl } = req.body;
    const updates: Record<string, string> = {};
    if (fullName !== undefined) updates.fullName = fullName;
    if (phone !== undefined) updates.phone = phone;
    if (avatarUrl !== undefined) updates.avatarUrl = avatarUrl;

    const user = await User.findByIdAndUpdate(
      req.user!.userId,
      { $set: updates },
      { new: true, runValidators: true }
    ).lean();

    if (!user) {
      throw new AppError('User not found', 404, 'USER_NOT_FOUND');
    }

    res.json({
      success: true,
      data: {
        id: String(user._id),
        fullName: user.fullName,
        email: user.email,
        phone: user.phone || '',
        avatarUrl: user.avatarUrl || '',
        role: user.role,
      },
    });
  })
);

usersRouter.post(
  '/me/avatar',
  imageUploadMiddleware.single('avatar'),
  asyncHandler(async (req, res) => {
    if (!req.file) {
      throw new AppError('Please select an image file', 400, 'FILE_REQUIRED');
    }
    const stored = await storeUploadedImage(req.file, 'avatars');
    const user = await User.findByIdAndUpdate(
      req.user!.userId,
      { $set: { avatarUrl: stored.url } },
      { new: true }
    ).lean();

    if (!user) {
      throw new AppError('User not found', 404, 'USER_NOT_FOUND');
    }

    res.json({
      success: true,
      data: {
        avatarUrl: user.avatarUrl,
        storageProvider: stored.storageProvider,
      },
    });
  })
);

usersRouter.put(
  '/me/password',
  validateBody(changePasswordSchema),
  asyncHandler(async (req, res) => {
    const { currentPassword, newPassword } = req.body;
    const user = await User.findById(req.user!.userId).select('+passwordHash');
    if (!user) {
      throw new AppError('User not found', 404, 'USER_NOT_FOUND');
    }

    const matches = await bcrypt.compare(currentPassword, user.passwordHash);
    if (!matches) {
      throw new AppError('Current password is incorrect', 400, 'INVALID_PASSWORD');
    }

    user.passwordHash = await bcrypt.hash(newPassword, 12);
    await user.save();

    res.json({ success: true, message: 'Password updated successfully' });
  })
);

usersRouter.post(
  '/me/fcm-token',
  validateBody(registerFcmTokenSchema),
  asyncHandler(async (req, res) => {
    await User.findByIdAndUpdate(req.user!.userId, {
      $addToSet: { fcmTokens: req.body.token },
    });
    res.json({ success: true, message: 'Device push token registered' });
  })
);
