import { z } from 'zod';
import { REPAIR_STATUSES } from '../models/RepairOrder';

export const createRepairOrderSchema = z.object({
  serviceId: z.string().min(1, 'Repair service is required'),
  garmentCategory: z.string().trim().min(2).max(40),
  garmentTitle: z.string().trim().min(2, 'Garment title is required').max(80),
  issueDescription: z.string().trim().min(5, 'Please describe the repair needed').max(1000),
  garmentPhotos: z.array(z.string().trim()).max(5).default([]),
  addressId: z.string().min(1, 'Pickup address is required'),
  pickupDate: z.string().refine((val) => !Number.isNaN(Date.parse(val)), 'Invalid pickup date'),
  pickupTimeSlot: z.string().trim().min(3).max(50).default('10:00 AM - 1:00 PM'),
  paymentMethod: z.enum(['cash_on_pickup', 'cash_on_delivery']).default('cash_on_pickup'),
});

export const updateRepairStatusSchema = z.object({
  status: z.enum(REPAIR_STATUSES),
  note: z.string().trim().max(300).optional(),
  finalQuotePrice: z.number().min(0).optional(),
});

export const checkRentalAvailabilitySchema = z.object({
  size: z.string().trim().min(1),
  startDate: z.string().refine((val) => !Number.isNaN(Date.parse(val)), 'Invalid start date'),
  endDate: z.string().refine((val) => !Number.isNaN(Date.parse(val)), 'Invalid end date'),
});

export const createRentalBookingSchema = z.object({
  productId: z.string().min(1, 'Rental product is required'),
  size: z.string().trim().min(1, 'Size is required'),
  startDate: z.string().refine((val) => !Number.isNaN(Date.parse(val)), 'Invalid start date'),
  endDate: z.string().refine((val) => !Number.isNaN(Date.parse(val)), 'Invalid end date'),
  addressId: z.string().min(1, 'Delivery address is required'),
  paymentMethod: z.enum(['cash_on_delivery']).default('cash_on_delivery'),
});
