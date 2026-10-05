import { Router } from 'express';
import { SafetyController } from './safety.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.post('/report', asyncHandler(SafetyController.reportUser));
router.post('/block', asyncHandler(SafetyController.blockUser));
router.delete('/block/:blockedId', asyncHandler(SafetyController.unblockUser));
router.get('/blocked', asyncHandler(SafetyController.getBlocked));

export const safetyRoutes = router;
