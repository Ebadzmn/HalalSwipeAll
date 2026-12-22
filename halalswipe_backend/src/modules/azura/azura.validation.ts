import { z } from 'zod';

export const azuraAskSchema = z.object({
  body: z.object({
    sessionId: z.string().optional(),
    targetProfileId: z.string().optional(),
    category: z.enum(['compatibility', 'icebreakers', 'deenAlignment', 'waliAdvice', 'general']).optional(),
    prompt: z.string().min(1, 'Prompt is required').max(3000),
  }),
});

export const azuraSettingsSchema = z.object({
  body: z
    .object({
      consent: z.boolean().optional(),
      shareMyProfile: z.boolean().optional(),
      shareMatchProfile: z.boolean().optional(),
    })
    .strict()
    .refine((b) => Object.keys(b).length > 0, 'Nothing to update'),
});
