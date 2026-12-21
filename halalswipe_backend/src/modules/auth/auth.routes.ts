import { Router } from 'express';
import { AuthController } from './auth.controller';
import { validate } from '../../middlewares/validate.middleware';
import { registerSchema, loginSchema, refreshTokenSchema, forgotPasswordSchema, verifyResetOtpSchema, resetPasswordSchema } from './auth.validation';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { authRateLimiter } from '../../middlewares/rate-limiter.middleware';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.post(
  '/register',
  authRateLimiter,
  validate(registerSchema),
  asyncHandler(AuthController.register),
);

router.post(
  '/login',
  authRateLimiter,
  validate(loginSchema),
  asyncHandler(AuthController.login),
);

router.post(
  '/refresh-token',
  validate(refreshTokenSchema),
  asyncHandler(AuthController.refreshToken),
);

router.post(
  '/logout',
  authMiddleware,
  asyncHandler(AuthController.logout),
);

router.post('/forgot-password', authRateLimiter, validate(forgotPasswordSchema), asyncHandler(AuthController.forgotPassword));
router.post('/verify-reset-otp', authRateLimiter, validate(verifyResetOtpSchema), asyncHandler(AuthController.verifyResetOtp));
router.post('/reset-password', authRateLimiter, validate(resetPasswordSchema), asyncHandler(AuthController.resetPassword));

export const authRoutes = router;
