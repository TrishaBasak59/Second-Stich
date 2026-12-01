import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { Notification } from '../../models/Notification';
import { asyncHandler } from '../../utils/asyncHandler';

export const notificationsRouter = Router();

notificationsRouter.use(authenticate);

notificationsRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const userId = req.user!.userId;
    const [items, unreadCount] = await Promise.all([
      Notification.find({ user: userId }).sort({ createdAt: -1 }).limit(50).lean(),
      Notification.countDocuments({ user: userId, isRead: false }),
    ]);

    res.json({
      success: true,
      data: items,
      meta: { unreadCount },
    });
  })
);

notificationsRouter.patch(
  '/read-all',
  asyncHandler(async (req, res) => {
    await Notification.updateMany(
      { user: req.user!.userId, isRead: false },
      { $set: { isRead: true } }
    );
    res.json({ success: true, message: 'All notifications marked as read' });
  })
);

notificationsRouter.patch(
  '/:id/read',
  asyncHandler(async (req, res) => {
    const item = await Notification.findOneAndUpdate(
      { _id: req.params.id, user: req.user!.userId },
      { $set: { isRead: true } },
      { new: true }
    );
    if (!item) {
      throw new AppError('Notification not found', 404, 'NOT_FOUND');
    }
    res.json({ success: true, data: item });
  })
);
