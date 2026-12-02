import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type ConversationDocument = Conversation & Document;

@Schema({ _id: false })
export class Reaction {
  @Prop({ required: true }) emoji: string;
  @Prop({ type: Types.ObjectId, ref: 'User', required: true }) userId: Types.ObjectId;
  @Prop({ enum: ['CLIENT', 'STAFF'], required: true }) role: string;
}

export const ReactionSchema = SchemaFactory.createForClass(Reaction);

@Schema()
export class Message {
  _id?: Types.ObjectId;

  @Prop({ type: Types.ObjectId, ref: 'User', required: true }) senderId: Types.ObjectId;
  @Prop({ enum: ['CLIENT', 'STAFF'], required: true }) senderRole: string;
  @Prop({ required: true, maxlength: 2000 }) content: string;
  @Prop({ default: Date.now }) createdAt: Date;
  @Prop() readAt?: Date;

  /** Optional link to the claim this message is about — set when staff messages "through" a claim. */
  @Prop({ type: Types.ObjectId, ref: 'Claim' }) claimId?: Types.ObjectId;
  /** Denormalized at send time so the UI can show a "Re: STB-..." tag without an extra lookup. */
  @Prop() claimReference?: string;

  /** One reaction per (userId) — toggling the same emoji again removes it, a different emoji replaces it. */
  @Prop({ type: [ReactionSchema], default: [] }) reactions: Reaction[];
}

export const MessageSchema = SchemaFactory.createForClass(Message);

@Schema({ timestamps: true })
export class Conversation {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true, unique: true })
  clientId: Types.ObjectId;

  @Prop({ type: Types.ObjectId, ref: 'User' })
  assignedAgentId?: Types.ObjectId;

  @Prop({ type: [MessageSchema], default: [] })
  messages: Message[];

  @Prop({ default: 0 }) clientUnreadCount: number;
  @Prop({ default: 0 }) staffUnreadCount: number;

  @Prop() lastMessageAt?: Date;
  @Prop({ maxlength: 200 }) lastMessagePreview?: string;
}

export const ConversationSchema = SchemaFactory.createForClass(Conversation);
