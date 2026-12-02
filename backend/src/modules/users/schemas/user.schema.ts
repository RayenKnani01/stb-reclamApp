import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type UserDocument = User & Document;

@Schema({ _id: false })
export class UserPreferences {
  @Prop({ default: true }) notifPush: boolean;
  @Prop({ default: true }) notifEmail: boolean;
  @Prop({ default: false }) notifSms: boolean;
  @Prop({ default: 'fr' }) language: string;
  @Prop({ default: false }) darkMode: boolean;
}

@Schema({ timestamps: true })
export class User {
  @Prop({ required: true, unique: true }) cin: string;
  @Prop({ required: true, unique: true }) numCompte: string;
  @Prop({ required: true }) fullName: string;
  @Prop({ required: true, unique: true, lowercase: true }) email: string;
  @Prop({ required: true }) phone: string;
  @Prop({ required: true }) passwordHash: string;
  @Prop({ enum: ['CLIENT', 'AGENT', 'ADMIN'], default: 'CLIENT' }) role: string;
  @Prop({ type: [String], default: [] }) fcmTokens: string[];
  @Prop({ default: true }) isActive: boolean;
  @Prop({ default: false }) isEmailVerified: boolean;
  @Prop({ default: 0 }) failedLoginAttempts: number;
  @Prop() lockUntil?: Date;
  @Prop({ type: UserPreferences, default: () => ({}) }) preferences: UserPreferences;
  @Prop() lastLogin?: Date;
}

export const UserSchema = SchemaFactory.createForClass(User);
