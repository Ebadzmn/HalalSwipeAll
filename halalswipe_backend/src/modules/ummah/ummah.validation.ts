import { z } from 'zod';

export const createPostSchema = z.object({
  body: z.object({
    title: z.string().min(3, 'Title must be at least 3 characters').max(200, 'Title cannot exceed 200 characters'),
    content: z.string().min(5, 'Content must be at least 5 characters').max(5000, 'Content cannot exceed 5000 characters'),
    category: z.string().default('Halal Marriage'),
    isAnonymous: z.boolean().optional().default(false),
  }),
});

export const createCommentSchema = z.object({
  body: z.object({
    content: z.string().min(1, 'Comment cannot be empty').max(1000, 'Comment cannot exceed 1000 characters'),
    isAnonymous: z.boolean().optional().default(false),
  }),
});

export const queryPostsSchema = z.object({
  query: z
    .object({
      page: z.string().optional(),
      limit: z.string().optional(),
      category: z.string().optional(),
      sort: z.enum(['latest', 'trending']).optional(),
    })
    .optional(),
});
