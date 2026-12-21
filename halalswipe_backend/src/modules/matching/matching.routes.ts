import { Router } from 'express';
import { MatchingController } from './matching.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { swipeActionSchema, feedFilterSchema } from './matching.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.get('/feed', validate(feedFilterSchema), asyncHandler(MatchingController.getFeed));
router.get('/daily', asyncHandler(MatchingController.getDaily));
router.get('/insights/:targetUserId', asyncHandler(MatchingController.getInsights));
router.get('/matches', asyncHandler(MatchingController.getMatches));
router.get('/likes-received', asyncHandler(MatchingController.getLikesReceived));
router.post('/swipe', validate(swipeActionSchema), asyncHandler(MatchingController.swipe));
router.post('/unmatch', asyncHandler(MatchingController.unmatch));

export const matchingRoutes = router;
