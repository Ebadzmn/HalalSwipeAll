import { Router } from 'express';
import { AuthController } from './auth.controller';
import { validate } from '../../middlewares/validate.middleware';
import { registerSchema, loginSchema, refreshTokenSchema } from './auth.validation';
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

export const authRoutes = router;
