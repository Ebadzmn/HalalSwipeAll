import { Router } from 'express';
import { MediaController } from './media.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.post('/upload-url', asyncHandler(MediaController.getUploadUrl));
router.post('/upload', asyncHandler(MediaController.uploadBase64));

export const mediaRoutes = router;
