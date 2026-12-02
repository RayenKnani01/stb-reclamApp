import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type ChatSessionDocument = ChatSession & Document;

@Schema({ _id: false })
export class ChatMessage {
  @Prop({ enum: ['user', 'assistant'], required: true }) role: string;
  @Prop({ required: true }) content: string;
  @Prop({ default: Date.now }) timestamp: Date;
}

@Schema({ timestamps: true })
export class ChatSession {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true }) userId: Types.ObjectId;
  @Prop({ type: [ChatMessage], default: [] }) messages: ChatMessage[];
}

export const ChatSessionSchema = SchemaFactory.createForClass(ChatSession);
