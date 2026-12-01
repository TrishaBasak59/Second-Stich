import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { Address } from '../../models/Address';
import { asyncHandler } from '../../utils/asyncHandler';
import { addressSchema } from '../../validators/userValidators';

export const addressesRouter = Router();

addressesRouter.use(authenticate);

addressesRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const addresses = await Address.find({ user: req.user!.userId })
      .sort({ isDefault: -1, updatedAt: -1 })
      .lean();
    res.json({ success: true, data: addresses });
  })
);

addressesRouter.post(
  '/',
  validateBody(addressSchema),
  asyncHandler(async (req, res) => {
    const userId = req.user!.userId;
    const count = await Address.countDocuments({ user: userId });
    const shouldBeDefault = req.body.isDefault ?? count === 0;

    if (shouldBeDefault) {
      await Address.updateMany({ user: userId }, { $set: { isDefault: false } });
    }

    const address = await Address.create({
      ...req.body,
      user: userId,
      isDefault: shouldBeDefault,
    });

    res.status(201).json({ success: true, data: address });
  })
);

addressesRouter.put(
  '/:id',
  validateBody(addressSchema.partial()),
  asyncHandler(async (req, res) => {
    const userId = req.user!.userId;
    if (req.body.isDefault) {
      await Address.updateMany({ user: userId }, { $set: { isDefault: false } });
    }

    const updated = await Address.findOneAndUpdate(
      { _id: req.params.id, user: userId },
      { $set: req.body },
      { new: true, runValidators: true }
    );

    if (!updated) {
      throw new AppError('Address not found', 404, 'ADDRESS_NOT_FOUND');
    }

    res.json({ success: true, data: updated });
  })
);

addressesRouter.patch(
  '/:id/default',
  asyncHandler(async (req, res) => {
    const userId = req.user!.userId;
    const target = await Address.findOne({ _id: req.params.id, user: userId });
    if (!target) {
      throw new AppError('Address not found', 404, 'ADDRESS_NOT_FOUND');
    }

    await Address.updateMany({ user: userId }, { $set: { isDefault: false } });
    target.isDefault = true;
    await target.save();

    res.json({ success: true, data: target });
  })
);

addressesRouter.delete(
  '/:id',
  asyncHandler(async (req, res) => {
    const userId = req.user!.userId;
    const deleted = await Address.findOneAndDelete({ _id: req.params.id, user: userId });
    if (!deleted) {
      throw new AppError('Address not found', 404, 'ADDRESS_NOT_FOUND');
    }

    if (deleted.isDefault) {
      const next = await Address.findOne({ user: userId }).sort({ updatedAt: -1 });
      if (next) {
        next.isDefault = true;
        await next.save();
      }
    }

    res.json({ success: true, message: 'Address deleted' });
  })
);
