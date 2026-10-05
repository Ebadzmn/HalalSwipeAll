import { Router } from 'express';
import { ChatController } from './chat.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { sendMessageSchema, getMessagesSchema } from './chat.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.get('/:matchId', validate(getMessagesSchema), asyncHandler(ChatController.getMessages));
router.post('/send', validate(sendMessageSchema), asyncHandler(ChatController.sendMessage));

export const chatRoutes = router;
