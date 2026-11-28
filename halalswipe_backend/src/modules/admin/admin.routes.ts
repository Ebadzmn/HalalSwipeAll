import { Router } from 'express';
import { AdminController } from './admin.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

// Require authenticated admin user
router.use(authMiddleware);

// Stats
router.get('/stats', asyncHandler(AdminController.getStats));

// Verifications
router.get('/verifications', asyncHandler(AdminController.getPendingVerifications));
router.patch('/verifications/:userId/decision', asyncHandler(AdminController.reviewVerification));

// Users
router.get('/users', asyncHandler(AdminController.getUsers));
router.delete('/users/:id', asyncHandler(AdminController.deleteUser));

// Reports
router.get('/reports', asyncHandler(AdminController.getReports));
router.patch('/reports/:id', asyncHandler(AdminController.resolveReport));

// Posts & comments moderation
router.delete('/posts/:id', asyncHandler(AdminController.deletePost));
router.delete('/comments/:id', asyncHandler(AdminController.deleteComment));

export const adminRoutes = router;
