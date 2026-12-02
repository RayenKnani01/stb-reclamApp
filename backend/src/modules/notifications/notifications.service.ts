import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectQueue } from '@nestjs/bull';
import { InjectModel } from '@nestjs/mongoose';
import { Queue } from 'bull';
import { Model, Types } from 'mongoose';
import {
  Notification,
  NotificationDocument,
} from './schemas/notification.schema';
import { RealtimeService } from '../realtime/realtime.service';

export interface NotificationPayload {
  userId: string;
  claimId?: string;
  type: string;
  title: string;
  body: string;
  channel?: 'PUSH' | 'EMAIL' | 'SMS';
}

@Injectable()
export class NotificationsService {
  constructor(
    @InjectModel(Notification.name)
    private readonly model: Model<NotificationDocument>,
    @InjectQueue('notifications') private readonly queue: Queue,
    private readonly realtimeService: RealtimeService,
  ) {}

  /** Persist + enqueue for delivery (FCM / email / SMS via the processor), and push live over WebSocket. */
  async enqueue(payload: NotificationPayload) {
    const doc = await this.model.create({
      ...payload,
      userId: new Types.ObjectId(payload.userId),
      claimId: payload.claimId ? new Types.ObjectId(payload.claimId) : undefined,
    });
    await this.queue.add('send', { notificationId: String(doc._id) }, {
      attempts: 3,
      backoff: { type: 'exponential', delay: 2000 },
    });
    this.realtimeService.emitToUser(payload.userId, 'notification:new', doc);
    return doc;
  }

  list(userId: string) {
    return this.model
      .find({ userId: new Types.ObjectId(userId) })
      .sort({ createdAt: -1 })
      .exec();
  }

  async markAsRead(userId: string, notificationId: string) {
    const result = await this.model
      .findOneAndUpdate(
        { _id: new Types.ObjectId(notificationId), userId: new Types.ObjectId(userId) },
        { isRead: true },
        { new: true }
      )
      .exec();
    if (!result) {
      throw new Error('Notification non trouvée');
    }
    this.realtimeService.emitToUser(userId, 'notification:read', { id: notificationId });
    return result;
  }

  async markAllRead(userId: string) {
    const result = await this.model
      .updateMany({ userId: new Types.ObjectId(userId), isRead: false }, { isRead: true })
      .exec();
    this.realtimeService.emitToUser(userId, 'notification:read-all', {});
    return result;
  }

  async deleteOne(userId: string, notificationId: string) {
    const result = await this.model
      .findOneAndDelete({
        _id: new Types.ObjectId(notificationId),
        userId: new Types.ObjectId(userId),
      })
      .exec();
    if (!result) {
      throw new Error('Notification non trouvée');
    }
    this.realtimeService.emitToUser(userId, 'notification:deleted', { id: notificationId });
    return result;
  }

  async deleteAll(userId: string): Promise<{ deletedCount?: number }> {
    const result = await this.model.deleteMany({ userId: new Types.ObjectId(userId) }).exec();
    this.realtimeService.emitToUser(userId, 'notification:deleted-all', {});
    return result;
  }

  /** Cascade cleanup when a claim is deleted — no realtime event needed, the claim is gone. */
  async deleteByClaimId(claimId: string): Promise<void> {
    await this.model.deleteMany({ claimId: new Types.ObjectId(claimId) }).exec();
  }
}
