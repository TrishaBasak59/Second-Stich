import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { RentalProduct } from '../../models/RentalProduct';
import { RepairService } from '../../models/RepairService';
import { Wishlist } from '../../models/Wishlist';
import { asyncHandler } from '../../utils/asyncHandler';
import { wishlistToggleSchema } from '../../validators/supportValidators';

export const wishlistRouter = Router();

wishlistRouter.use(authenticate);

wishlistRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const itemType = typeof req.query.itemType === 'string' ? req.query.itemType : '';
    const filter: Record<string, unknown> = { user: req.user!.userId };
    if (itemType === 'rental' || itemType === 'service') {
      filter.itemType = itemType;
    }

    const items = await Wishlist.find(filter)
      .populate('rentalProduct')
      .populate('repairService')
      .sort({ createdAt: -1 })
      .lean();

    res.json({ success: true, data: items });
  })
);

wishlistRouter.post(
  '/toggle',
  validateBody(wishlistToggleSchema),
  asyncHandler(async (req, res) => {
    const { itemType, rentalProductId, repairServiceId } = req.body;
    const userId = req.user!.userId;

    if (itemType === 'rental') {
      if (!rentalProductId) {
        throw new AppError('rentalProductId is required', 400, 'VALIDATION_ERROR');
      }
      const product = await RentalProduct.findById(rentalProductId).lean();
      if (!product) {
        throw new AppError('Rental product not found', 404, 'RENTAL_NOT_FOUND');
      }
      const existing = await Wishlist.findOne({ user: userId, rentalProduct: rentalProductId });
      if (existing) {
        await existing.deleteOne();
        res.json({ success: true, data: { saved: false, itemType: 'rental', rentalProductId } });
        return;
      }
      const created = await Wishlist.create({
        user: userId,
        itemType: 'rental',
        rentalProduct: rentalProductId,
      });
      res.status(201).json({
        success: true,
        data: { saved: true, id: String(created._id), itemType: 'rental', rentalProductId },
      });
      return;
    }

    if (!repairServiceId) {
      throw new AppError('repairServiceId is required', 400, 'VALIDATION_ERROR');
    }
    const service = await RepairService.findById(repairServiceId).lean();
    if (!service) {
      throw new AppError('Repair service not found', 404, 'SERVICE_NOT_FOUND');
    }
    const existing = await Wishlist.findOne({ user: userId, repairService: repairServiceId });
    if (existing) {
      await existing.deleteOne();
      res.json({ success: true, data: { saved: false, itemType: 'service', repairServiceId } });
      return;
    }
    const created = await Wishlist.create({
      user: userId,
      itemType: 'service',
      repairService: repairServiceId,
    });
    res.status(201).json({
      success: true,
      data: { saved: true, id: String(created._id), itemType: 'service', repairServiceId },
    });
  })
);

wishlistRouter.delete(
  '/:id',
  asyncHandler(async (req, res) => {
    const deleted = await Wishlist.findOneAndDelete({
      _id: req.params.id,
      user: req.user!.userId,
    });
    if (!deleted) {
      throw new AppError('Wishlist item not found', 404, 'NOT_FOUND');
    }
    res.json({ success: true, message: 'Removed from saved items' });
  })
);
