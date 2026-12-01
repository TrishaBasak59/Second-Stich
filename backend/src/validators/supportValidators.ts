import { z } from 'zod';

export const wishlistToggleSchema = z.object({
  itemType: z.enum(['rental', 'service']).default('rental'),
  rentalProductId: z.string().optional(),
  repairServiceId: z.string().optional(),
});

export const createReviewSchema = z.object({
  targetType: z.enum(['repair_order', 'rental_product', 'repair_service']),
  targetId: z.string().min(1),
  rating: z.number().int().min(1).max(5),
  comment: z.string().trim().min(3, 'Please share a brief review').max(1000),
});

export const createSupportRequestSchema = z.object({
  subject: z.string().trim().min(3, 'Subject is required').max(140),
  category: z.enum(['repair', 'rental', 'booking', 'payment', 'general']).default('general'),
  orderRef: z.string().trim().max(40).optional(),
  message: z.string().trim().min(10, 'Please describe how we can help').max(2000),
});
