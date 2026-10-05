import { z } from 'zod';

export const azuraAskSchema = z.object({
  body: z.object({
    sessionId: z.string().optional(),
    targetProfileId: z.string().optional(),
    category: z.enum(['compatibility', 'icebreakers', 'deenAlignment', 'waliAdvice', 'general']).optional(),
    prompt: z.string().min(1, 'Prompt is required').max(3000),
  }),
});

