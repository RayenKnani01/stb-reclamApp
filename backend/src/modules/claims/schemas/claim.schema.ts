import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type ClaimDocument = Claim & Document;

export const CLAIM_STATUSES = [
  'SOUMISE',
  'EN_ATTENTE',
  'EN_COURS',
  'EN_ESCALADE',
  'RESOLUE',
  'CLOTUREE',
  'REJETEE',
] as const;
export type ClaimStatus = (typeof CLAIM_STATUSES)[number];

@Schema({ _id: false })
export class AiPrediction {
  @Prop() category: string;
  @Prop() confidence: number;
  @Prop() suggestedPriority: string;
  @Prop() priorityScore: number;
}

@Schema({ _id: false })
export class Attachment {
  @Prop() filename: string;
  @Prop() url: string;
  @Prop() mimeType: string;
  @Prop() sizeBytes: number;
  @Prop({ default: Date.now }) uploadedAt: Date;
}

@Schema({ timestamps: true })
export class Claim {
  @Prop({ required: true, unique: true }) reference: string;
  @Prop({ type: Types.ObjectId, ref: 'User', required: true }) clientId: Types.ObjectId;
  @Prop({ required: true }) title: string;
  @Prop({ required: true }) description: string;
  @Prop({ required: true }) category: string;
  @Prop() subCategory: string;
  @Prop({ enum: ['LOW', 'MEDIUM', 'HIGH'], default: 'MEDIUM' }) priority: string;
  @Prop({ enum: CLAIM_STATUSES, default: 'SOUMISE' }) status: ClaimStatus;
  @Prop({ type: Types.ObjectId, ref: 'User' }) assignedAgentId?: Types.ObjectId;
  @Prop() slaDeadline: Date;
  @Prop({ type: AiPrediction }) aiPrediction?: AiPrediction;
  @Prop({ type: [Attachment], default: [] }) attachments: Attachment[];
  @Prop({ min: 1, max: 5 }) rating?: number;
  @Prop() ratingComment?: string;
  @Prop() closedAt?: Date;
}

export const ClaimSchema = SchemaFactory.createForClass(Claim);

// Required for the $text search used by both the client claims list
// (ClaimsService.list) and the admin claims list (AdminService.listClaims) —
// without this index, any request with a `search` query throws a MongoDB
// "text index required" error.
ClaimSchema.index({ title: 'text', description: 'text', reference: 'text' });
