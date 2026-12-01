import mongoose, { Document, Schema, Types } from 'mongoose';

export interface IReview extends Document {
  user: Types.ObjectId;
  targetType: 'repair_order' | 'rental_product' | 'repair_service';
  repairOrder?: Types.ObjectId;
  rentalProduct?: Types.ObjectId;
  repairService?: Types.ObjectId;
  rating: number;
  comment: string;
  createdAt: Date;
  updatedAt: Date;
}

const reviewSchema = new Schema<IReview>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    targetType: {
      type: String,
      enum: ['repair_order', 'rental_product', 'repair_service'],
      required: true,
    },
    repairOrder: { type: Schema.Types.ObjectId, ref: 'RepairOrder' },
    rentalProduct: { type: Schema.Types.ObjectId, ref: 'RentalProduct' },
    repairService: { type: Schema.Types.ObjectId, ref: 'RepairService' },
    rating: { type: Number, required: true, min: 1, max: 5 },
    comment: { type: String, required: true, trim: true, maxlength: 1000 },
  },
  { timestamps: true }
);

export const Review = mongoose.model<IReview>('Review', reviewSchema);
