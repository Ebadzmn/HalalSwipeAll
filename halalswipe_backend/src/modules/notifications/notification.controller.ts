import { Response } from 'express';
import { NotificationService } from './notification.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';

const notificationService = new NotificationService();

export class NotificationController {
  static testNotification = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    await notificationService.sendPushNotification(
      req.user!.id,
      'HalalSwipe Test Alert',
      'This is a test notification from HalalSwipe API.',
    );
    ResponseBuilder.success(res, null, 'Test notification triggered');
  };
}
