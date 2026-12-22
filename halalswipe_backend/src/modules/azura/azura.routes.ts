import { Router } from 'express';
import { AzuraController } from './azura.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { azuraAskSchema, azuraSettingsSchema } from './azura.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.post('/ask', validate(azuraAskSchema), asyncHandler(AzuraController.ask));
router.get('/settings', asyncHandler(AzuraController.getSettings));
router.put('/settings', validate(azuraSettingsSchema), asyncHandler(AzuraController.updateSettings));
router.delete('/sessions', asyncHandler(AzuraController.clearAllSessions));
router.get('/sessions', asyncHandler(AzuraController.getSessions));
router.get('/sessions/:sessionId', asyncHandler(AzuraController.getSession));
router.delete('/sessions/:sessionId', asyncHandler(AzuraController.clearSession));

export const azuraRoutes = router;

