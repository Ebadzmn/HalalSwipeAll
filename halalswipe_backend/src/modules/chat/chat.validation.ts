import { z } from 'zod';

export const sendMessageSchema = z.object({
  body: z.object({
    matchId: z.string().min(1, 'Match ID is required'),
    content: z.string().max(2000).optional().default(''),
    mediaUrl: z.string().optional(),
  }),
});

export const getMessagesSchema = z.object({
  params: z.object({
    matchId: z.string().min(1, 'Match ID is required').optional(),
  }).optional(),
  query: z.object({
    page: z.string().optional(),
    limit: z.string().optional(),
  }),
});

