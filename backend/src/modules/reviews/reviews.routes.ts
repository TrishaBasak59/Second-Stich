import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { RentalProduct } from '../../models/RentalProduct';
import { RepairOrder } from '../../models/RepairOrder';
import { Review } from '../../models/Review';
import { asyncHandler } from '../../utils/asyncHandler';
import { createReviewSchema } from '../../validators/supportValidators';

export const reviewsRouter = Router();

reviewsRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const targetType = typeof req.query.targetType === 'string' ? req.query.targetType : '';
    const targetId = typeof req.query.targetId === 'string' ? req.query.targetId : '';

    const filter: Record<string, unknown> = {};
    if (targetType === 'rental_product' && targetId) {
      filter.targetType = 'rental_product';
      filter.rentalProduct = targetId;
    } else if (targetType === 'repair_service' && targetId) {
      filter.targetType = 'repair_service';
      filter.repairService = targetId;
    }

    const reviews = await Review.find(filter)
      .populate('user', 'fullName avatarUrl')
      .sort({ createdAt: -1 })
      .limit(30)
      .lean();

    res.json({ success: true, data: reviews });
  })
);

reviewsRouter.post(
  '/',
  authenticate,
  validateBody(createReviewSchema),
  asyncHandler(async (req, res) => {
    const { targetType, targetId, rating, comment } = req.body;
    const userId = req.user!.userId;

    if (targetType === 'repair_order') {
      const order = await RepairOrder.findOne({ _id: targetId, user: userId });
      if (!order) {
        throw new AppError('Repair order not found', 404, 'ORDER_NOT_FOUND');
      }
      if (order.status !== 'Completed') {
        throw new AppError('You can review a repair once it is completed', 400, 'ORDER_NOT_COMPLETED');
      }
      if (order.reviewSubmitted) {
        throw new AppError('You have already reviewed this repair order', 409, 'ALREADY_REVIEWED');
      }

      const review = await Review.create({
        user: userId,
        targetType: 'repair_order',
        repairOrder: order._id,
        repairService: order.service,
        rating,
        comment,
      });

      order.reviewSubmitted = true;
      await order.save();

      res.status(201).json({ success: true, data: review });
      return;
    }

    if (targetType === 'rental_product') {
      const product = await RentalProduct.findById(targetId);
      if (!product) {
        throw new AppError('Rental product not found', 404, 'RENTAL_NOT_FOUND');
      }

      const review = await Review.create({
        user: userId,
        targetType: 'rental_product',
        rentalProduct: product._id,
        rating,
        comment,
      });

      const stats = await Review.aggregate([
        { $match: { targetType: 'rental_product', rentalProduct: product._id } },
        { $group: { _id: null, avg: { $avg: '$rating' }, count: { $sum: 1 } } },
      ]);

      if (stats[0]) {
        product.ratingAverage = Number(stats[0].avg.toFixed(1));
        product.reviewCount = stats[0].count;
        await product.save();
      }

      res.status(201).json({ success: true, data: review });
      return;
    }

    const review = await Review.create({
      user: userId,
      targetType: 'repair_service',
      repairService: targetId,
      rating,
      comment,
    });

    res.status(201).json({ success: true, data: review });
  })
);
