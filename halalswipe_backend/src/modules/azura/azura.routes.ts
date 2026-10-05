import { Router } from 'express';
import { AzuraController } from './azura.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { azuraAskSchema } from './azura.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.post('/ask', validate(azuraAskSchema), asyncHandler(AzuraController.ask));
router.get('/session/:sessionId', asyncHandler(AzuraController.getSession));

export const azuraRoutes = router;
