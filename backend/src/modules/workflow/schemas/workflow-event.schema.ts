import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type WorkflowEventDocument = WorkflowEvent & Document;

@Schema({ timestamps: { createdAt: 'timestamp', updatedAt: false } })
export class WorkflowEvent {
  @Prop({ type: Types.ObjectId, ref: 'Claim', required: true }) claimId: Types.ObjectId;
  @Prop({ type: Types.ObjectId, ref: 'User' }) actorId?: Types.ObjectId;
  @Prop() fromStatus: string;
  @Prop({ required: true }) toStatus: string;
  @Prop() comment?: string;
  @Prop() timestamp: Date;
}

export const WorkflowEventSchema = SchemaFactory.createForClass(WorkflowEvent);
