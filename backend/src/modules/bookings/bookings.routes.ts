import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { Address } from '../../models/Address';
import { RENTAL_BOOKING_STATUSES, RentalBooking } from '../../models/RentalBooking';
import { createAndDispatchNotification } from '../../services/notificationService';
import { generateOrderCode } from '../../services/orderCodeService';
import { asyncHandler } from '../../utils/asyncHandler';
import { createRentalBookingSchema } from '../../validators/bookingValidators';
import { calculateRentalAvailability } from '../rentals/rentals.routes';

export const bookingsRouter = Router();

bookingsRouter.use(authenticate);

bookingsRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const status = typeof req.query.status === 'string' ? req.query.status.trim() : '';
    const page = Math.max(1, Number(req.query.page || 1));
    const limit = Math.min(50, Math.max(1, Number(req.query.limit || 20)));

    const filter: Record<string, unknown> = { user: req.user!.userId };
    if (status && (RENTAL_BOOKING_STATUSES as readonly string[]).includes(status)) {
      filter.status = status;
    } else if (status === 'active') {
      filter.status = { $in: ['Pending', 'Confirmed', 'Active'] };
    }

    const [items, total] = await Promise.all([
      RentalBooking.find(filter)
        .populate('product', 'title category occasion condition images pricePerPeriod periodDays')
        .sort({ createdAt: -1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .lean(),
      RentalBooking.countDocuments(filter),
    ]);

    res.json({
      success: true,
      data: items,
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  })
);

bookingsRouter.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const booking = await RentalBooking.findOne({
      _id: req.params.id,
      user: req.user!.userId,
    })
      .populate('product')
      .lean();

    if (!booking) {
      throw new AppError('Rental booking not found', 404, 'BOOKING_NOT_FOUND');
    }

    res.json({ success: true, data: booking });
  })
);

bookingsRouter.post(
  '/',
  validateBody(createRentalBookingSchema),
  asyncHandler(async (req, res) => {
    const { productId, size, startDate, endDate, addressId, paymentMethod } = req.body;

    const address = await Address.findOne({ _id: addressId, user: req.user!.userId }).lean();
    if (!address) {
      throw new AppError('Selected delivery address not found', 404, 'ADDRESS_NOT_FOUND');
    }

    const start = new Date(startDate);
    start.setHours(0, 0, 0, 0);
    const end = new Date(endDate);
    end.setHours(23, 59, 59, 999);

    const availability = await calculateRentalAvailability({
      productId,
      size,
      startDate: start,
      endDate: end,
    });

    if (!availability.available) {
      throw new AppError(
        'This garment is already booked for the selected dates and size. Please choose different dates.',
        409,
        'RENTAL_UNAVAILABLE',
        { conflictingBookings: availability.conflictingBookings }
      );
    }

    const bookingCode = generateOrderCode('SSR');
    const booking = await RentalBooking.create({
      bookingCode,
      user: req.user!.userId,
      product: availability.product._id,
      productTitleSnapshot: availability.product.title,
      productImageSnapshot: availability.product.images[0] || '',
      size,
      startDate: start,
      endDate: end,
      durationDays: availability.durationDays,
      rentalSubtotal: availability.rentalSubtotal,
      deliveryFee: availability.deliveryFee,
      cleaningFee: availability.cleaningFee,
      securityDeposit: availability.securityDeposit,
      totalAmount: availability.totalAmount,
      deliveryAddress: {
        label: address.label,
        recipientName: address.recipientName,
        phone: address.phone,
        street: address.street,
        area: address.area,
        city: address.city,
        notes: address.notes,
      },
      status: 'Confirmed',
      paymentMethod,
    });

    await createAndDispatchNotification({
      userId: req.user!.userId,
      title: 'Booking confirmed',
      body: `Rental #${bookingCode} for ${availability.product.title} (${size}) is confirmed.`,
      type: 'rental_booking',
      referenceId: String(booking._id),
    });

    res.status(201).json({ success: true, data: booking });
  })
);

bookingsRouter.patch(
  '/:id/cancel',
  asyncHandler(async (req, res) => {
    const booking = await RentalBooking.findOne({
      _id: req.params.id,
      user: req.user!.userId,
    });

    if (!booking) {
      throw new AppError('Rental booking not found', 404, 'BOOKING_NOT_FOUND');
    }

    if (!['Pending', 'Confirmed'].includes(booking.status)) {
      throw new AppError('This rental booking can no longer be cancelled', 400, 'CANNOT_CANCEL');
    }

    booking.status = 'Cancelled';
    await booking.save();

    await createAndDispatchNotification({
      userId: req.user!.userId,
      title: 'Rental booking cancelled',
      body: `Booking #${booking.bookingCode} has been cancelled.`,
      type: 'rental_booking',
      referenceId: String(booking._id),
    });

    res.json({ success: true, data: booking });
  })
);
