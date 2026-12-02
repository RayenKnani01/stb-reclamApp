import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type NotificationDocument = Notification & Document;

@Schema({ timestamps: { createdAt: true, updatedAt: false } })
export class Notification {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true }) userId: Types.ObjectId;
  @Prop({ type: Types.ObjectId, ref: 'Claim' }) claimId?: Types.ObjectId;
  @Prop({ required: true }) type: string;
  @Prop({ required: true }) title: string;
  @Prop({ required: true }) body: string;
  @Prop({ default: false }) isRead: boolean;
  @Prop({ enum: ['PUSH', 'EMAIL', 'SMS'], default: 'PUSH' }) channel: string;
  @Prop({ enum: ['SENT', 'DELIVERED', 'FAILED'], default: 'SENT' }) status: string;
}

export const NotificationSchema = SchemaFactory.createForClass(Notification);
