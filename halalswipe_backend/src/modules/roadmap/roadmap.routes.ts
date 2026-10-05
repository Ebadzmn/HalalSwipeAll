import { Router } from 'express';
import { RoadmapController } from './roadmap.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import {
  stageApproveSchema,
  toggleTopicSchema,
  submitReflectionSchema,
  pauseRoadmapSchema,
  scheduleMeetingSchema,
} from './roadmap.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.get('/:matchId', asyncHandler(RoadmapController.getProgress));
router.post('/:matchId/approve', validate(stageApproveSchema), asyncHandler(RoadmapController.approveStage));
router.post('/:matchId/topic-toggle', validate(toggleTopicSchema), asyncHandler(RoadmapController.toggleTopic));
router.post('/:matchId/reflection', validate(submitReflectionSchema), asyncHandler(RoadmapController.submitReflection));
router.post('/:matchId/pause', validate(pauseRoadmapSchema), asyncHandler(RoadmapController.pauseRoadmap));

router.post('/barakah-room/schedule', validate(scheduleMeetingSchema), asyncHandler(RoadmapController.scheduleBarakahMeeting));
router.get('/barakah-room/token/:meetingId', asyncHandler(RoadmapController.getMeetingToken));

export const roadmapRoutes = router;

