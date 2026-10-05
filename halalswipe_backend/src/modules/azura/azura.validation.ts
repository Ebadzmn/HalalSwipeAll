import { z } from 'zod';

export const azuraAskSchema = z.object({
  body: z.object({
    sessionId: z.string().uuid().optional(),
    prompt: z.string().min(1, 'Prompt is required').max(3000),
  }),
});
