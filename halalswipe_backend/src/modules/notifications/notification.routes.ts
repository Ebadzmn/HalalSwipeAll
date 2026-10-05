import { Router } from 'express';
import { NotificationController } from './notification.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.post('/test', asyncHandler(NotificationController.testNotification));

export const notificationRoutes = router;
