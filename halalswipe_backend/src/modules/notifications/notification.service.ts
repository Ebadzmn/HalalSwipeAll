import { User } from '../../database/models';
import { firebaseAdmin } from '../../config/firebase';
import { logger } from '../../config/logger';

export class NotificationService {
  async sendPushNotification(userId: string, title: string, body: string, dataPayload?: Record<string, string>) {
    const user = await User.findById(userId).select('deviceTokens');

    if (!user || user.deviceTokens.length === 0) {
      logger.info(`No active device tokens found for user ${userId}`);
      return;
    }

    try {
      if (firebaseAdmin.apps.length > 0) {
        await firebaseAdmin.messaging().sendEachForMulticast({
          tokens: user.deviceTokens,
          notification: { title, body },
          data: dataPayload,
        });
        logger.info(`Push notification sent to user ${userId}`);
      }
    } catch (error) {
      logger.warn('Failed to send FCM push notification:', error);
    }
  }
}
