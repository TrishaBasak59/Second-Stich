import mongoose, { Document, Schema } from 'mongoose';

export type UserRole = 'customer' | 'tailor' | 'admin';

export interface IUser extends Document {
  fullName: string;
  email: string;
  phone?: string;
  passwordHash: string;
  avatarUrl?: string;
  role: UserRole;
  fcmTokens: string[];
  refreshTokenHashes: string[];
  resetOtpHash?: string;
  resetOtpExpiresAt?: Date;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const userSchema = new Schema<IUser>(
  {
    fullName: { type: String, required: true, trim: true, minlength: 2, maxlength: 80 },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true, index: true },
    phone: { type: String, trim: true },
    passwordHash: { type: String, required: true, select: false },
    avatarUrl: { type: String, default: '' },
    role: { type: String, enum: ['customer', 'tailor', 'admin'], default: 'customer' },
    fcmTokens: { type: [String], default: [] },
    refreshTokenHashes: { type: [String], default: [], select: false },
    resetOtpHash: { type: String, select: false },
    resetOtpExpiresAt: { type: Date, select: false },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true }
);

export const User = mongoose.model<IUser>('User', userSchema);
