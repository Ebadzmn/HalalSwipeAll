import { Router } from 'express';
import { UmmahController } from './ummah.controller';
import { authMiddleware } from '../../middlewares/auth.middleware';
import { validate } from '../../middlewares/validate.middleware';
import { createPostSchema, createCommentSchema, queryPostsSchema } from './ummah.validation';
import { asyncHandler } from '../../common/utils/async-handler';

const router = Router();

router.use(authMiddleware);

// Discussions / Posts Routes
router.get('/posts', validate(queryPostsSchema), asyncHandler(UmmahController.getPosts));
router.post('/posts', validate(createPostSchema), asyncHandler(UmmahController.createPost));
router.get('/posts/:postId', asyncHandler(UmmahController.getPostById));
router.delete('/posts/:postId', asyncHandler(UmmahController.deletePost));
router.post('/posts/:postId/like', asyncHandler(UmmahController.toggleLike));

// Comments Routes
router.get('/posts/:postId/comments', asyncHandler(UmmahController.getComments));
router.post('/posts/:postId/comments', validate(createCommentSchema), asyncHandler(UmmahController.addComment));
router.delete('/comments/:commentId', asyncHandler(UmmahController.deleteComment));

// Resources & Guides Routes
router.get('/resources', asyncHandler(UmmahController.getResources));
router.get('/resources/:idOrSlug', asyncHandler(UmmahController.getResourceDetail));

export const ummahRoutes = router;
