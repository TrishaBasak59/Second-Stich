import { Router } from 'express';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { RentalBooking } from '../../models/RentalBooking';
import { RentalProduct } from '../../models/RentalProduct';
import { Review } from '../../models/Review';
import { asyncHandler } from '../../utils/asyncHandler';
import { checkRentalAvailabilitySchema } from '../../validators/bookingValidators';

export const rentalsRouter = Router();

export async function calculateRentalAvailability(params: {
  productId: string;
  size: string;
  startDate: Date;
  endDate: Date;
}) {
  const product = await RentalProduct.findOne({ _id: params.productId, isActive: true }).lean();
  if (!product) {
    throw new AppError('Rental garment not found', 404, 'RENTAL_NOT_FOUND');
  }

  if (!product.sizes.includes(params.size)) {
    throw new AppError(
      `Size ${params.size} is not available for this garment`,
      400,
      'INVALID_SIZE'
    );
  }

  const start = new Date(params.startDate);
  start.setHours(0, 0, 0, 0);
  const end = new Date(params.endDate);
  end.setHours(23, 59, 59, 999);

  const today = new Date();
  today.setHours(0, 0, 0, 0);

  if (start < today) {
    throw new AppError('Start date cannot be in the past', 400, 'INVALID_DATE_RANGE');
  }
  if (end < start) {
    throw new AppError('Return date must be on or after start date', 400, 'INVALID_DATE_RANGE');
  }

  const msPerDay = 24 * 60 * 60 * 1000;
  const durationDays = Math.max(1, Math.round((end.getTime() - start.getTime()) / msPerDay));

  const overlapping = await RentalBooking.find({
    product: product._id,
    size: params.size,
    status: { $nin: ['Cancelled', 'Returned', 'Completed'] },
    startDate: { $lte: end },
    endDate: { $gte: start },
  })
    .select('startDate endDate bookingCode')
    .lean();

  const periods = Math.max(1, Math.ceil(durationDays / product.periodDays));
  const rentalSubtotal = product.pricePerPeriod * periods;
  const deliveryFee = 80;
  const cleaningFee = product.cleaningFee;
  const securityDeposit = product.securityDeposit;
  const totalAmount = rentalSubtotal + deliveryFee + cleaningFee;

  return {
    product,
    available: overlapping.length === 0,
    conflictingBookings: overlapping.map((b) => ({
      startDate: b.startDate,
      endDate: b.endDate,
    })),
    durationDays,
    rentalSubtotal,
    deliveryFee,
    cleaningFee,
    securityDeposit,
    totalAmount,
  };
}

rentalsRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const q = typeof req.query.q === 'string' ? req.query.q.trim() : '';
    const category = typeof req.query.category === 'string' ? req.query.category.trim() : '';
    const occasion = typeof req.query.occasion === 'string' ? req.query.occasion.trim() : '';
    const size = typeof req.query.size === 'string' ? req.query.size.trim() : '';
    const featured = req.query.featured === 'true';
    const sortParam = typeof req.query.sort === 'string' ? req.query.sort : 'featured';
    const minPrice = req.query.minPrice ? Number(req.query.minPrice) : undefined;
    const maxPrice = req.query.maxPrice ? Number(req.query.maxPrice) : undefined;
    const page = Math.max(1, Number(req.query.page || 1));
    const limit = Math.min(50, Math.max(1, Number(req.query.limit || 20)));

    const filter: Record<string, unknown> = { isActive: true };
    if (q) {
      filter.$or = [
        { title: { $regex: q, $options: 'i' } },
        { description: { $regex: q, $options: 'i' } },
        { category: { $regex: q, $options: 'i' } },
        { occasion: { $regex: q, $options: 'i' } },
      ];
    }
    if (category && category.toLowerCase() !== 'all') {
      filter.category = { $regex: `^${category}$`, $options: 'i' };
    }
    if (occasion && occasion.toLowerCase() !== 'all') {
      filter.occasion = { $regex: `^${occasion}$`, $options: 'i' };
    }
    if (size && size.toLowerCase() !== 'all') {
      filter.sizes = size;
    }
    if (featured) {
      filter.isFeatured = true;
    }
    if (minPrice !== undefined || maxPrice !== undefined) {
      filter.pricePerPeriod = {
        ...(minPrice !== undefined ? { $gte: minPrice } : {}),
        ...(maxPrice !== undefined ? { $lte: maxPrice } : {}),
      };
    }

    let sort: Record<string, 1 | -1> = { isFeatured: -1, createdAt: -1 };
    if (sortParam === 'price_asc') sort = { pricePerPeriod: 1 };
    else if (sortParam === 'price_desc') sort = { pricePerPeriod: -1 };
    else if (sortParam === 'rating') sort = { ratingAverage: -1 };
    else if (sortParam === 'newest') sort = { createdAt: -1 };

    const [items, total] = await Promise.all([
      RentalProduct.find(filter)
        .sort(sort)
        .skip((page - 1) * limit)
        .limit(limit)
        .lean(),
      RentalProduct.countDocuments(filter),
    ]);

    res.json({
      success: true,
      data: items,
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  })
);

rentalsRouter.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const idParam = String(req.params.id);
    const product = await RentalProduct.findOne({
      $or: [
        ...(idParam.match(/^[0-9a-fA-F]{24}$/) ? [{ _id: idParam }] : []),
        { slug: idParam },
      ],
      isActive: true,
    }).lean();

    if (!product) {
      throw new AppError('Rental garment not found', 404, 'RENTAL_NOT_FOUND');
    }

    const reviews = await Review.find({
      targetType: 'rental_product',
      rentalProduct: product._id,
    })
      .populate('user', 'fullName avatarUrl')
      .sort({ createdAt: -1 })
      .limit(10)
      .lean();

    res.json({
      success: true,
      data: {
        ...product,
        reviews,
      },
    });
  })
);

rentalsRouter.post(
  '/:id/availability',
  validateBody(checkRentalAvailabilitySchema),
  asyncHandler(async (req, res) => {
    const { size, startDate, endDate } = req.body;
    const result = await calculateRentalAvailability({
      productId: String(req.params.id),
      size,
      startDate: new Date(startDate),
      endDate: new Date(endDate),
    });

    res.json({
      success: true,
      data: {
        available: result.available,
        conflictingBookings: result.conflictingBookings,
        durationDays: result.durationDays,
        rentalSubtotal: result.rentalSubtotal,
        deliveryFee: result.deliveryFee,
        cleaningFee: result.cleaningFee,
        securityDeposit: result.securityDeposit,
        totalAmount: result.totalAmount,
      },
    });
  })
);
