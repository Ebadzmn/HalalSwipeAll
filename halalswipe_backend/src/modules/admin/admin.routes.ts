import { Router } from 'express';
import { AdminController } from './admin.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { roleMiddleware } from '../../middlewares/role.middleware';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

// Require authenticated admin or moderator user
router.use(authMiddleware);
router.use(roleMiddleware(['ADMIN', 'MODERATOR']));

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

// Ummah Community & Resources management
router.get('/ummah/posts', asyncHandler(AdminController.getUmmahPosts));
router.delete('/ummah/posts/:id', asyncHandler(AdminController.deletePost));
router.post('/ummah/resources', asyncHandler(AdminController.createUmmahResource));
router.delete('/ummah/resources/:id', asyncHandler(AdminController.deleteUmmahResource));

export const adminRoutes = router;
