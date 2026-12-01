import mongoose, { Document, Schema, Types } from 'mongoose';

export const RENTAL_BOOKING_STATUSES = [
  'Pending',
  'Confirmed',
  'Active',
  'Returned',
  'Completed',
  'Cancelled',
] as const;

export type RentalBookingStatus = (typeof RENTAL_BOOKING_STATUSES)[number];

export interface IRentalBooking extends Document {
  bookingCode: string;
  user: Types.ObjectId;
  product: Types.ObjectId;
  productTitleSnapshot: string;
  productImageSnapshot: string;
  size: string;
  startDate: Date;
  endDate: Date;
  durationDays: number;
  rentalSubtotal: number;
  deliveryFee: number;
  cleaningFee: number;
  securityDeposit: number;
  totalAmount: number;
  deliveryAddress: {
    label: string;
    recipientName: string;
    phone: string;
    street: string;
    area: string;
    city: string;
    notes?: string;
  };
  returnInstructions: string;
  status: RentalBookingStatus;
  paymentMethod: 'cash_on_delivery';
  paymentStatus: 'Pending' | 'Paid' | 'Refunded';
  createdAt: Date;
  updatedAt: Date;
}

const rentalBookingSchema = new Schema<IRentalBooking>(
  {
    bookingCode: { type: String, required: true, unique: true, index: true },
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    product: { type: Schema.Types.ObjectId, ref: 'RentalProduct', required: true, index: true },
    productTitleSnapshot: { type: String, required: true },
    productImageSnapshot: { type: String, required: true },
    size: { type: String, required: true, trim: true },
    startDate: { type: Date, required: true, index: true },
    endDate: { type: Date, required: true, index: true },
    durationDays: { type: Number, required: true, min: 1 },
    rentalSubtotal: { type: Number, required: true, min: 0 },
    deliveryFee: { type: Number, required: true, min: 0, default: 80 },
    cleaningFee: { type: Number, required: true, min: 0, default: 0 },
    securityDeposit: { type: Number, required: true, min: 0, default: 500 },
    totalAmount: { type: Number, required: true, min: 0 },
    deliveryAddress: {
      label: { type: String, required: true },
      recipientName: { type: String, required: true },
      phone: { type: String, required: true },
      street: { type: String, required: true },
      area: { type: String, required: true },
      city: { type: String, required: true },
      notes: { type: String },
    },
    returnInstructions: {
      type: String,
      default: 'Please place the garment in its SecondStitch garment bag on the return date. Our courier will collect it.',
    },
    status: { type: String, enum: RENTAL_BOOKING_STATUSES, default: 'Confirmed', index: true },
    paymentMethod: { type: String, enum: ['cash_on_delivery'], default: 'cash_on_delivery' },
    paymentStatus: { type: String, enum: ['Pending', 'Paid', 'Refunded'], default: 'Pending' },
  },
  { timestamps: true }
);

rentalBookingSchema.index({ product: 1, size: 1, startDate: 1, endDate: 1, status: 1 });

export const RentalBooking = mongoose.model<IRentalBooking>('RentalBooking', rentalBookingSchema);
