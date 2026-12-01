import { z } from 'zod';

export const updateProfileSchema = z.object({
  fullName: z.string().trim().min(2).max(80).optional(),
  phone: z.string().trim().min(7).max(20).optional().or(z.literal('')),
  avatarUrl: z.string().trim().max(500).optional(),
});

export const changePasswordSchema = z.object({
  currentPassword: z.string().min(1, 'Current password is required'),
  newPassword: z.string().min(8, 'New password must be at least 8 characters').max(72),
});

export const registerFcmTokenSchema = z.object({
  token: z.string().trim().min(10, 'Invalid FCM token'),
});

export const addressSchema = z.object({
  label: z.string().trim().min(1).max(30).default('Home'),
  recipientName: z.string().trim().min(2, 'Recipient name is required').max(80),
  phone: z.string().trim().min(7, 'Phone number is required').max(24),
  street: z.string().trim().min(3, 'Street address is required').max(160),
  area: z.string().trim().min(2, 'Area is required').max(80),
  city: z.string().trim().min(2).max(60).default('Dhaka'),
  postalCode: z.string().trim().max(20).optional(),
  notes: z.string().trim().max(240).optional(),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  isDefault: z.boolean().optional(),
});
