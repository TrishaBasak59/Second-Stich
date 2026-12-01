import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { AppError } from '../../middleware/errorHandler';
import { validateBody } from '../../middleware/validate';
import { Address } from '../../models/Address';
import { REPAIR_STATUSES, RepairOrder, RepairStatus } from '../../models/RepairOrder';
import { RepairService } from '../../models/RepairService';
import { createAndDispatchNotification } from '../../services/notificationService';
import { generateOrderCode } from '../../services/orderCodeService';
import { imageUploadMiddleware, storeUploadedImage } from '../../services/storageService';
import { asyncHandler } from '../../utils/asyncHandler';
import {
  createRepairOrderSchema,
  updateRepairStatusSchema,
} from '../../validators/bookingValidators';

export const repairsRouter = Router();

repairsRouter.use(authenticate);

const STATUS_TIMELINE_TITLES: Record<RepairStatus, { title: string; note: string }> = {
  Pending: {
    title: 'Request received',
    note: 'Your repair request is confirmed.',
  },
  Accepted: {
    title: 'Accepted by atelier',
    note: 'A specialist tailor has been assigned.',
  },
  'Pickup Scheduled': {
    title: 'Pickup scheduled',
    note: 'Our courier is scheduled to collect your garment.',
  },
  'Picked Up': {
    title: 'Pickup completed',
    note: 'Your garment reached our tailor.',
  },
  'In Progress': {
    title: 'Repair in progress',
    note: 'Careful work is underway.',
  },
  'Quality Check': {
    title: 'Quality check',
    note: 'Final inspection before return.',
  },
  'Ready for Return': {
    title: 'On its way home',
    note: 'Your garment is packed and ready for delivery.',
  },
  Completed: {
    title: 'Completed',
    note: 'Delivered back to your wardrobe.',
  },
  Cancelled: {
    title: 'Cancelled',
    note: 'This repair order was cancelled.',
  },
};

repairsRouter.post(
  '/upload',
  imageUploadMiddleware.array('photos', 5),
  asyncHandler(async (req, res) => {
    const files = (req.files as Express.Multer.File[]) || [];
    if (files.length === 0) {
      throw new AppError('Please attach at least one garment photo', 400, 'FILES_REQUIRED');
    }

    const uploaded = await Promise.all(files.map((file) => storeUploadedImage(file, 'repairs')));
    res.status(201).json({
      success: true,
      data: {
        urls: uploaded.map((item) => item.url),
      },
    });
  })
);

repairsRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const status = typeof req.query.status === 'string' ? req.query.status.trim() : '';
    const page = Math.max(1, Number(req.query.page || 1));
    const limit = Math.min(50, Math.max(1, Number(req.query.limit || 20)));

    const filter: Record<string, unknown> = { user: req.user!.userId };
    if (status && (REPAIR_STATUSES as readonly string[]).includes(status)) {
      filter.status = status;
    } else if (status === 'active') {
      filter.status = { $nin: ['Completed', 'Cancelled'] };
    }

    const [items, total] = await Promise.all([
      RepairOrder.find(filter)
        .populate('service', 'title category imageUrl basePrice estimatedDays')
        .sort({ createdAt: -1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .lean(),
      RepairOrder.countDocuments(filter),
    ]);

    res.json({
      success: true,
      data: items,
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  })
);

repairsRouter.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const isStaff = req.user!.role === 'admin' || req.user!.role === 'tailor';
    const order = await RepairOrder.findOne({
      _id: req.params.id,
      ...(isStaff ? {} : { user: req.user!.userId }),
    })
      .populate('service', 'title category imageUrl basePrice estimatedDays whatsIncluded')
      .lean();

    if (!order) {
      throw new AppError('Repair order not found', 404, 'ORDER_NOT_FOUND');
    }

    res.json({ success: true, data: order });
  })
);

repairsRouter.post(
  '/',
  validateBody(createRepairOrderSchema),
  asyncHandler(async (req, res) => {
    const {
      serviceId,
      garmentCategory,
      garmentTitle,
      issueDescription,
      garmentPhotos,
      addressId,
      pickupDate,
      pickupTimeSlot,
      paymentMethod,
    } = req.body;

    const [service, address] = await Promise.all([
      RepairService.findOne({ _id: serviceId, isActive: true }).lean(),
      Address.findOne({ _id: addressId, user: req.user!.userId }).lean(),
    ]);

    if (!service) {
      throw new AppError('Selected repair service not found', 404, 'SERVICE_NOT_FOUND');
    }
    if (!address) {
      throw new AppError('Selected pickup address not found', 404, 'ADDRESS_NOT_FOUND');
    }

    const pickupFee = 80;
    const estimatedPrice = service.basePrice;
    const totalPrice = estimatedPrice + pickupFee;
    const orderCode = generateOrderCode('SS');

    const order = await RepairOrder.create({
      orderCode,
      user: req.user!.userId,
      service: service._id,
      serviceTitleSnapshot: service.title,
      garmentCategory,
      garmentTitle,
      issueDescription,
      garmentPhotos,
      pickupAddress: {
        label: address.label,
        recipientName: address.recipientName,
        phone: address.phone,
        street: address.street,
        area: address.area,
        city: address.city,
        notes: address.notes,
      },
      pickupDate: new Date(pickupDate),
      pickupTimeSlot,
      estimatedPrice,
      pickupFee,
      totalPrice,
      status: 'Pending',
      timeline: [
        {
          status: 'Pending',
          title: STATUS_TIMELINE_TITLES.Pending.title,
          note: STATUS_TIMELINE_TITLES.Pending.note,
          timestamp: new Date(),
        },
      ],
      paymentMethod,
    });

    await createAndDispatchNotification({
      userId: req.user!.userId,
      title: 'Repair booking confirmed',
      body: `Order #${orderCode} for ${garmentTitle} has been received.`,
      type: 'repair_booking',
      referenceId: String(order._id),
    });

    res.status(201).json({ success: true, data: order });
  })
);

repairsRouter.patch(
  '/:id/status',
  validateBody(updateRepairStatusSchema),
  asyncHandler(async (req, res) => {
    const { status, note, finalQuotePrice } = req.body as {
      status: RepairStatus;
      note?: string;
      finalQuotePrice?: number;
    };

    const isStaff = req.user!.role === 'admin' || req.user!.role === 'tailor';
    const order = await RepairOrder.findOne({
      _id: req.params.id,
      ...(isStaff ? {} : { user: req.user!.userId }),
    });

    if (!order) {
      throw new AppError('Repair order not found', 404, 'ORDER_NOT_FOUND');
    }

    if (!isStaff) {
      if (status !== 'Cancelled') {
        throw new AppError('Only tailors or admins can advance repair status', 403, 'FORBIDDEN');
      }
      if (!['Pending', 'Accepted', 'Pickup Scheduled'].includes(order.status)) {
        throw new AppError(
          'Order cannot be cancelled after pickup has occurred',
          400,
          'CANNOT_CANCEL'
        );
      }
    }

    order.status = status;
    if (finalQuotePrice !== undefined && isStaff) {
      order.finalQuotePrice = finalQuotePrice;
      order.totalPrice = finalQuotePrice + order.pickupFee;
    }

    const meta = STATUS_TIMELINE_TITLES[status];
    order.timeline.push({
      status,
      title: meta.title,
      note: note || meta.note,
      timestamp: new Date(),
    });
    await order.save();

    await createAndDispatchNotification({
      userId: order.user,
      title: 'Repair update',
      body: `Order #${order.orderCode}: ${meta.title} — ${note || meta.note}`,
      type: status === 'Pickup Scheduled' ? 'pickup_scheduled' : 'repair_status',
      referenceId: String(order._id),
    });

    res.json({ success: true, data: order });
  })
);
