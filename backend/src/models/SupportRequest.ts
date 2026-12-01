import mongoose, { Document, Schema, Types } from 'mongoose';

export interface ISupportRequest extends Document {
  ticketCode: string;
  user: Types.ObjectId;
  subject: string;
  category: 'repair' | 'rental' | 'booking' | 'payment' | 'general';
  orderRef?: string;
  message: string;
  status: 'Open' | 'In Review' | 'Resolved';
  adminReply?: string;
  createdAt: Date;
  updatedAt: Date;
}

const supportRequestSchema = new Schema<ISupportRequest>(
  {
    ticketCode: { type: String, required: true, unique: true },
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    subject: { type: String, required: true, trim: true, maxlength: 140 },
    category: {
      type: String,
      enum: ['repair', 'rental', 'booking', 'payment', 'general'],
      default: 'general',
    },
    orderRef: { type: String, trim: true },
    message: { type: String, required: true, trim: true, maxlength: 2000 },
    status: { type: String, enum: ['Open', 'In Review', 'Resolved'], default: 'Open' },
    adminReply: { type: String, trim: true },
  },
  { timestamps: true }
);

export const SupportRequest = mongoose.model<ISupportRequest>(
  'SupportRequest',
  supportRequestSchema
);
