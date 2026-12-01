import mongoose, { Document, Schema } from 'mongoose';

export interface IRentalProduct extends Document {
  title: string;
  slug: string;
  brand?: string;
  category: string;
  occasion: string;
  condition: 'MINT' | 'VERY GOOD' | 'EXCELLENT';
  description: string;
  careNotes: string;
  images: string[];
  sizes: string[];
  pricePerPeriod: number;
  periodDays: number;
  cleaningFee: number;
  securityDeposit: number;
  isFeatured: boolean;
  isActive: boolean;
  ratingAverage: number;
  reviewCount: number;
  createdAt: Date;
  updatedAt: Date;
}

const rentalProductSchema = new Schema<IRentalProduct>(
  {
    title: { type: String, required: true, trim: true },
    slug: { type: String, required: true, unique: true, lowercase: true, trim: true },
    brand: { type: String, trim: true, default: 'SecondStitch Atelier' },
    category: { type: String, required: true, trim: true, index: true },
    occasion: { type: String, required: true, trim: true, index: true },
    condition: { type: String, enum: ['MINT', 'VERY GOOD', 'EXCELLENT'], default: 'VERY GOOD' },
    description: { type: String, required: true, trim: true },
    careNotes: { type: String, default: 'Dry clean only. Professional care included in rental.' },
    images: { type: [String], required: true, default: [] },
    sizes: { type: [String], required: true, default: ['S', 'M', 'L'] },
    pricePerPeriod: { type: Number, required: true, min: 0 },
    periodDays: { type: Number, required: true, min: 1, default: 3 },
    cleaningFee: { type: Number, required: true, min: 0, default: 0 },
    securityDeposit: { type: Number, required: true, min: 0, default: 500 },
    isFeatured: { type: Boolean, default: false },
    isActive: { type: Boolean, default: true },
    ratingAverage: { type: Number, default: 4.8, min: 0, max: 5 },
    reviewCount: { type: Number, default: 0, min: 0 },
  },
  { timestamps: true }
);

rentalProductSchema.index({ title: 'text', description: 'text', category: 'text', occasion: 'text' });

export const RentalProduct = mongoose.model<IRentalProduct>('RentalProduct', rentalProductSchema);
