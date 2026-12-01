import mongoose, { Document, Schema, Types } from 'mongoose';

export type NotificationType =
  | 'repair_booking'
  | 'repair_status'
  | 'pickup_scheduled'
  | 'rental_booking'
  | 'rental_return'
  | 'account';

export interface INotification extends Document {
  user: Types.ObjectId;
  title: string;
  body: string;
  type: NotificationType;
  referenceId?: string;
  isRead: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const notificationSchema = new Schema<INotification>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    title: { type: String, required: true, trim: true },
    body: { type: String, required: true, trim: true },
    type: {
      type: String,
      enum: [
        'repair_booking',
        'repair_status',
        'pickup_scheduled',
        'rental_booking',
        'rental_return',
        'account',
      ],
      default: 'account',
    },
    referenceId: { type: String },
    isRead: { type: Boolean, default: false, index: true },
  },
  { timestamps: true }
);

export const Notification = mongoose.model<INotification>('Notification', notificationSchema);
