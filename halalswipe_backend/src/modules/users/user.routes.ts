import { Router } from 'express';
import { UserController } from './user.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { updateUserSchema } from './user.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

router.get('/me', asyncHandler(UserController.getMe));
router.patch('/me', validate(updateUserSchema), asyncHandler(UserController.updateMe));

export const userRoutes = router;
