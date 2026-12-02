import { Process, Processor } from '@nestjs/bull';
import { Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Job } from 'bull';
import * as admin from 'firebase-admin';
import { Model } from 'mongoose';
import { User, UserDocument } from '../../users/schemas/user.schema';
import { Notification, NotificationDocument } from '../schemas/notification.schema';

/** Lazily initialized once per process; null if Firebase env vars aren't configured. */
let firebaseApp: admin.app.App | null | undefined;

function getFirebaseApp(): admin.app.App | null {
  if (firebaseApp !== undefined) return firebaseApp;

  const projectId = process.env.FIREBASE_PROJECT_ID;
  const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
  const privateKey = process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n');

  if (!projectId || !clientEmail || !privateKey) {
    firebaseApp = null;
    return null;
  }

  firebaseApp = admin.initializeApp({
    credential: admin.credential.cert({ projectId, clientEmail, privateKey }),
  });
  return firebaseApp;
}

@Processor('notifications')
export class NotificationProcessor {
  private readonly logger = new Logger(NotificationProcessor.name);

  constructor(
    @InjectModel(Notification.name)
    private readonly notificationModel: Model<NotificationDocument>,
    @InjectModel(User.name)
    private readonly userModel: Model<UserDocument>,
  ) {}

  @Process('send')
  async handleSend(job: Job<{ notificationId: string }>) {
    const { notificationId } = job.data;
    const notification = await this.notificationModel.findById(notificationId).exec();
    if (!notification) {
      this.logger.warn(`Notification ${notificationId} not found — skipping delivery`);
      return;
    }

    if (notification.channel !== 'PUSH') {
      // EMAIL/SMS delivery isn't implemented — leave as SENT (persisted + visible in-app).
      return;
    }

    const app = getFirebaseApp();
    if (!app) {
      this.logger.warn(
        'FIREBASE_PROJECT_ID/CLIENT_EMAIL/PRIVATE_KEY not configured — skipping push delivery (notification stays SENT)',
      );
      return;
    }

    const user = await this.userModel.findById(notification.userId).exec();
    const tokens = user?.fcmTokens ?? [];
    if (tokens.length === 0) {
      notification.status = 'FAILED';
      await notification.save();
      return;
    }

    try {
      const response = await admin.messaging(app).sendEachForMulticast({
        tokens,
        notification: { title: notification.title, body: notification.body },
        data: notification.claimId ? { claimId: String(notification.claimId) } : {},
      });
      notification.status = response.successCount > 0 ? 'DELIVERED' : 'FAILED';
      await notification.save();
      this.logger.log(
        `Notification ${notificationId}: ${response.successCount}/${tokens.length} delivered ` +
          `(attempt ${job.attemptsMade + 1})`,
      );
    } catch (err) {
      notification.status = 'FAILED';
      await notification.save();
      throw err; // rethrow so Bull retries per the enqueue()'s attempts/backoff config
    }
  }
}
