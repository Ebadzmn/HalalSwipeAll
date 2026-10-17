import { Router } from 'express';
import { ProfileController } from './profile.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import {
  updateBasicInfoSchema,
  updateLifestyleSchema,
  updateDeenSchema,
  updateIntentionsSchema,
  updateDealbreakersSchema,
  verifyProfileSchema,
  submitVerificationSchema,
  updateProfileWizardSchema,
  updatePrivacySchema,
} from './profile.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.get('/', asyncHandler(ProfileController.getProfile));
router.patch('/basic-info', validate(updateBasicInfoSchema), asyncHandler(ProfileController.updateBasicInfo));
router.patch('/lifestyle', validate(updateLifestyleSchema), asyncHandler(ProfileController.updateLifestyle));
router.patch('/deen', validate(updateDeenSchema), asyncHandler(ProfileController.updateDeen));
router.patch('/intentions', validate(updateIntentionsSchema), asyncHandler(ProfileController.updateIntentions));
router.patch('/dealbreakers', validate(updateDealbreakersSchema), asyncHandler(ProfileController.updateDealbreakers));
router.patch('/privacy', validate(updatePrivacySchema), asyncHandler(ProfileController.updatePrivacy));
router.post('/verify', validate(verifyProfileSchema), asyncHandler(ProfileController.verifyProfile));
router.post('/verification/submit', validate(submitVerificationSchema), asyncHandler(ProfileController.submitVerification));
router.get('/verification/status', asyncHandler(ProfileController.getVerificationStatus));
router.post('/complete-setup', asyncHandler(ProfileController.completeSetup));

// Generic wizard fallback
router.put('/wizard', validate(updateProfileWizardSchema), asyncHandler(ProfileController.updateWizard));

// View any user profile by userId or profileId
router.get('/:id', asyncHandler(ProfileController.getProfileById));

export const profileRoutes = router;
