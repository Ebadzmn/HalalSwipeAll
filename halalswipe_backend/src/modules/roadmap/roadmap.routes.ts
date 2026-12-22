import { Router, Response, NextFunction } from 'express';
import { RoadmapController, BarakahTokenRequest } from './roadmap.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import {
  respondRoadmapStartSchema,
  stageApproveSchema,
  toggleTopicSchema,
  submitReflectionSchema,
  pauseRoadmapSchema,
  scheduleMeetingSchema,
  inviteWaliSchema,
  requestWaliOtpSchema,
  verifyWaliOtpSchema,
  submitTopicAnswersSchema,
} from './roadmap.validation';
import { asyncHandler } from '../../common/utils/async-handler';
import { JwtUtil } from '../../common/utils/jwt.util';
import { UnauthorizedError } from '../../common/errors/unauthorized.error';
import { ErrorCodes } from '../../common/constants/error-codes';
import { User } from '../../database/models';
import { waliOtpRateLimiter } from '../../middlewares/rate-limiter.middleware';

const router = Router();

/**
 * Accepts either a standard logged-in User JWT or a meeting-scoped Guest Wali JWT.
 */
const barakahTokenAuthMiddleware = async (
  req: BarakahTokenRequest,
  res: Response,
  next: NextFunction,
): Promise<void> => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next(new UnauthorizedError('Authorization token is required', ErrorCodes.UNAUTHORIZED_ACCESS));
  }

  const token = authHeader.split(' ')[1];
  try {
    const guestPayload = JwtUtil.verifyWaliGuestToken(token);
    req.waliGuest = guestPayload;
    return next();
  } catch {
    // Fall back to standard user JWT verification
  }

  try {
    const payload = JwtUtil.verifyAccessToken(token);
    const user = await User.findById(payload.id).select('_id role email');
    if (!user) {
      return next(new UnauthorizedError('User account not found or has been deleted', ErrorCodes.UNAUTHORIZED_ACCESS));
    }
    req.user = payload;
    return next();
  } catch (error: any) {
    if (error.name === 'TokenExpiredError') {
      return next(new UnauthorizedError('Session expired. Please log in again', ErrorCodes.TOKEN_EXPIRED));
    }
    return next(new UnauthorizedError('Invalid access token', ErrorCodes.INVALID_TOKEN));
  }
};

// Public Guest Wali Magic-Link + OTP verification endpoints
router.post('/barakah-room/wali/request-otp', waliOtpRateLimiter, validate(requestWaliOtpSchema), asyncHandler(RoadmapController.requestWaliOtp));
router.post('/barakah-room/wali/verify-otp', waliOtpRateLimiter, validate(verifyWaliOtpSchema), asyncHandler(RoadmapController.verifyWaliOtp));

// Accepts either Match User JWT or verified Guest Wali JWT (authorization enforced in service)
router.get('/barakah-room/token/:meetingId', barakahTokenAuthMiddleware, asyncHandler(RoadmapController.getMeetingToken));

router.use(authMiddleware);

router.get('/:matchId', asyncHandler(RoadmapController.getProgress));
router.get('/:matchId/compatibility', asyncHandler(RoadmapController.getCompatibilityJourney));
router.get('/:matchId/topics/:topic/questions', asyncHandler(RoadmapController.getTopicQuestions));
router.post('/:matchId/topics/:topic/answers', validate(submitTopicAnswersSchema), asyncHandler(RoadmapController.submitTopicAnswers));
router.post('/:matchId/request-start', asyncHandler(RoadmapController.requestStart));
router.post('/:matchId/respond-start', validate(respondRoadmapStartSchema), asyncHandler(RoadmapController.respondStart));
router.post('/:matchId/approve', validate(stageApproveSchema), asyncHandler(RoadmapController.approveStage));
router.post('/:matchId/topic-toggle', validate(toggleTopicSchema), asyncHandler(RoadmapController.toggleTopic));
router.post('/:matchId/reflection', validate(submitReflectionSchema), asyncHandler(RoadmapController.submitReflection));
router.post('/:matchId/pause', validate(pauseRoadmapSchema), asyncHandler(RoadmapController.pauseRoadmap));
router.post('/:matchId/recalculate-compatibility', asyncHandler(RoadmapController.recalculateCompatibility));
router.post('/:matchId/nikah-task-toggle', asyncHandler(RoadmapController.toggleNikahTask));

router.post('/barakah-room/schedule', validate(scheduleMeetingSchema), asyncHandler(RoadmapController.scheduleBarakahMeeting));
router.post('/barakah-room/:meetingId/cancel', asyncHandler(RoadmapController.cancelBarakahMeeting));
router.post('/barakah-room/:meetingId/invite-wali', validate(inviteWaliSchema), asyncHandler(RoadmapController.inviteWali));

export const roadmapRoutes = router;

