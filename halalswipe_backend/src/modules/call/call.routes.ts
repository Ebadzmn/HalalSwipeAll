import { Router } from 'express';
import { CallController } from './call.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';

const router = Router();
const callController = new CallController();

// Protected route: requires JWT authentication
router.get('/token', authMiddleware, (req, res, next) => {
  callController.getCallToken(req, res).catch(next);
});

export { router as callRoutes };
