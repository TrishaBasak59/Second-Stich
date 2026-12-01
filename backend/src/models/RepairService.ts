import mongoose, { Document, Schema } from 'mongoose';

export interface IRepairService extends Document {
  title: string;
  slug: string;
  category: string;
  garmentTypes: string[];
  description: string;
  whatsIncluded: string[];
  basePrice: number;
  estimatedDays: number;
  imageUrl: string;
  isFeatured: boolean;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const repairServiceSchema = new Schema<IRepairService>(
  {
    title: { type: String, required: true, trim: true },
    slug: { type: String, required: true, unique: true, lowercase: true, trim: true },
    category: { type: String, required: true, trim: true, index: true },
    garmentTypes: { type: [String], default: ['Tops', 'Trousers', 'Dresses', 'Outerwear'] },
    description: { type: String, required: true, trim: true },
    whatsIncluded: { type: [String], default: [] },
    basePrice: { type: Number, required: true, min: 0 },
    estimatedDays: { type: Number, required: true, min: 1, default: 3 },
    imageUrl: { type: String, required: true },
    isFeatured: { type: Boolean, default: false },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true }
);

repairServiceSchema.index({ title: 'text', description: 'text', category: 'text' });

export const RepairService = mongoose.model<IRepairService>('RepairService', repairServiceSchema);
