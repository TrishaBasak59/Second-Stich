import mongoose, { Document, Schema, Types } from 'mongoose';

export interface IAddress extends Document {
  user: Types.ObjectId;
  label: string;
  recipientName: string;
  phone: string;
  street: string;
  area: string;
  city: string;
  postalCode?: string;
  notes?: string;
  latitude?: number;
  longitude?: number;
  isDefault: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const addressSchema = new Schema<IAddress>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    label: { type: String, required: true, trim: true, maxlength: 30, default: 'Home' },
    recipientName: { type: String, required: true, trim: true, maxlength: 80 },
    phone: { type: String, required: true, trim: true, maxlength: 24 },
    street: { type: String, required: true, trim: true, maxlength: 160 },
    area: { type: String, required: true, trim: true, maxlength: 80 },
    city: { type: String, required: true, trim: true, maxlength: 60, default: 'Dhaka' },
    postalCode: { type: String, trim: true, maxlength: 20 },
    notes: { type: String, trim: true, maxlength: 240 },
    latitude: { type: Number },
    longitude: { type: Number },
    isDefault: { type: Boolean, default: false },
  },
  { timestamps: true }
);

export const Address = mongoose.model<IAddress>('Address', addressSchema);
