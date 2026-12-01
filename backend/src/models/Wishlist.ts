import mongoose, { Document, Schema, Types } from 'mongoose';

export interface IWishlist extends Document {
  user: Types.ObjectId;
  itemType: 'rental' | 'service';
  rentalProduct?: Types.ObjectId;
  repairService?: Types.ObjectId;
  createdAt: Date;
}

const wishlistSchema = new Schema<IWishlist>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    itemType: { type: String, enum: ['rental', 'service'], required: true, default: 'rental' },
    rentalProduct: { type: Schema.Types.ObjectId, ref: 'RentalProduct' },
    repairService: { type: Schema.Types.ObjectId, ref: 'RepairService' },
  },
  { timestamps: true }
);

wishlistSchema.index(
  { user: 1, rentalProduct: 1 },
  { unique: true, partialFilterExpression: { rentalProduct: { $exists: true } } }
);
wishlistSchema.index(
  { user: 1, repairService: 1 },
  { unique: true, partialFilterExpression: { repairService: { $exists: true } } }
);

export const Wishlist = mongoose.model<IWishlist>('Wishlist', wishlistSchema);
