import { z } from 'zod';

export const submitReadinessSchema = z.object({
  body: z.object({
    answers: z
      .array(z.object({ questionId: z.string().min(1), optionIndex: z.number().int().min(0).max(3) }))
      .min(1),
  }),
});

export const intentStatementSchema = z.object({
  body: z.object({
    statement: z.string().trim().min(30, 'Please write at least 30 characters').max(600),
  }),
});
