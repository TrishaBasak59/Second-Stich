import mongoose, { Document, Schema, Types } from 'mongoose';

export const REPAIR_STATUSES = [
  'Pending',
  'Accepted',
  'Pickup Scheduled',
  'Picked Up',
  'In Progress',
  'Quality Check',
  'Ready for Return',
  'Completed',
  'Cancelled',
] as const;

export type RepairStatus = (typeof REPAIR_STATUSES)[number];

export interface IRepairTimelineEntry {
  status: RepairStatus;
  title: string;
  note: string;
  timestamp: Date;
}

export interface IRepairOrder extends Document {
  orderCode: string;
  user: Types.ObjectId;
  service: Types.ObjectId;
  serviceTitleSnapshot: string;
  garmentCategory: string;
  garmentTitle: string;
  issueDescription: string;
  garmentPhotos: string[];
  pickupAddress: {
    label: string;
    recipientName: string;
    phone: string;
    street: string;
    area: string;
    city: string;
    notes?: string;
  };
  pickupDate: Date;
  pickupTimeSlot: string;
  estimatedPrice: number;
  pickupFee: number;
  totalPrice: number;
  finalQuotePrice?: number;
  status: RepairStatus;
  timeline: IRepairTimelineEntry[];
  paymentMethod: 'cash_on_pickup' | 'cash_on_delivery';
  paymentStatus: 'Pending' | 'Paid';
  reviewSubmitted: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const repairTimelineSchema = new Schema<IRepairTimelineEntry>(
  {
    status: { type: String, enum: REPAIR_STATUSES, required: true },
    title: { type: String, required: true },
    note: { type: String, required: true },
    timestamp: { type: Date, default: Date.now },
  },
  { _id: false }
);

const repairOrderSchema = new Schema<IRepairOrder>(
  {
    orderCode: { type: String, required: true, unique: true, index: true },
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    service: { type: Schema.Types.ObjectId, ref: 'RepairService', required: true },
    serviceTitleSnapshot: { type: String, required: true },
    garmentCategory: { type: String, required: true, trim: true },
    garmentTitle: { type: String, required: true, trim: true },
    issueDescription: { type: String, required: true, trim: true, maxlength: 1000 },
    garmentPhotos: { type: [String], default: [] },
    pickupAddress: {
      label: { type: String, required: true },
      recipientName: { type: String, required: true },
      phone: { type: String, required: true },
      street: { type: String, required: true },
      area: { type: String, required: true },
      city: { type: String, required: true },
      notes: { type: String },
    },
    pickupDate: { type: Date, required: true },
    pickupTimeSlot: { type: String, required: true, default: '10:00 AM - 1:00 PM' },
    estimatedPrice: { type: Number, required: true, min: 0 },
    pickupFee: { type: Number, required: true, min: 0, default: 80 },
    totalPrice: { type: Number, required: true, min: 0 },
    finalQuotePrice: { type: Number, min: 0 },
    status: { type: String, enum: REPAIR_STATUSES, default: 'Pending', index: true },
    timeline: { type: [repairTimelineSchema], default: [] },
    paymentMethod: {
      type: String,
      enum: ['cash_on_pickup', 'cash_on_delivery'],
      default: 'cash_on_pickup',
    },
    paymentStatus: { type: String, enum: ['Pending', 'Paid'], default: 'Pending' },
    reviewSubmitted: { type: Boolean, default: false },
  },
  { timestamps: true }
);

export const RepairOrder = mongoose.model<IRepairOrder>('RepairOrder', repairOrderSchema);
