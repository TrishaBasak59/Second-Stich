import { Router } from 'express';
import { AppError } from '../../middleware/errorHandler';
import { RepairService } from '../../models/RepairService';
import { asyncHandler } from '../../utils/asyncHandler';

export const servicesRouter = Router();

servicesRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const q = typeof req.query.q === 'string' ? req.query.q.trim() : '';
    const category = typeof req.query.category === 'string' ? req.query.category.trim() : '';
    const garmentType =
      typeof req.query.garmentType === 'string' ? req.query.garmentType.trim() : '';
    const featured = req.query.featured === 'true';
    const page = Math.max(1, Number(req.query.page || 1));
    const limit = Math.min(50, Math.max(1, Number(req.query.limit || 20)));

    const filter: Record<string, unknown> = { isActive: true };
    if (q) {
      filter.$or = [
        { title: { $regex: q, $options: 'i' } },
        { description: { $regex: q, $options: 'i' } },
        { category: { $regex: q, $options: 'i' } },
      ];
    }
    if (category && category.toLowerCase() !== 'all') {
      filter.category = { $regex: `^${category}$`, $options: 'i' };
    }
    if (garmentType && garmentType.toLowerCase() !== 'all') {
      filter.garmentTypes = { $in: [new RegExp(`^${garmentType}$`, 'i')] };
    }
    if (featured) {
      filter.isFeatured = true;
    }

    const [items, total] = await Promise.all([
      RepairService.find(filter)
        .sort({ isFeatured: -1, basePrice: 1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .lean(),
      RepairService.countDocuments(filter),
    ]);

    res.json({
      success: true,
      data: items,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    });
  })
);

servicesRouter.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const idParam = String(req.params.id);
    const service = await RepairService.findOne({
      $or: [
        ...(idParam.match(/^[0-9a-fA-F]{24}$/) ? [{ _id: idParam }] : []),
        { slug: idParam },
      ],
      isActive: true,
    }).lean();

    if (!service) {
      throw new AppError('Repair service not found', 404, 'SERVICE_NOT_FOUND');
    }

    res.json({ success: true, data: service });
  })
);
