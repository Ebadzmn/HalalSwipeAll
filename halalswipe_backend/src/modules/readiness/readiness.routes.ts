import { Router } from 'express';
import { ReadinessController } from './readiness.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { asyncHandler } from '../../common/utils/async-handler';
import { submitReadinessSchema, intentStatementSchema } from './readiness.validation';

const router = Router();
router.use(authMiddleware);

router.get('/questions', asyncHandler(ReadinessController.questions));
router.get('/status', asyncHandler(ReadinessController.status));
router.post('/submit', validate(submitReadinessSchema), asyncHandler(ReadinessController.submit));
router.put('/intent-statement', validate(intentStatementSchema), asyncHandler(ReadinessController.saveIntentStatement));

export const readinessRoutes = router;
