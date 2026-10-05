import { z } from 'zod';

export const swipeActionSchema = z.object({
  body: z.object({
    targetUserId: z.string().min(1),
    action: z.enum(['PASS', 'LIKE', 'SUPERLIKE']),
  }),
});

export const feedFilterSchema = z.object({
  query: z.object({
    page: z.string().optional(),
    limit: z.string().optional(),
    latitude: z.string().optional(),
    longitude: z.string().optional(),
    maxDistanceMiles: z.string().optional(),
    city: z.string().optional(),
    country: z.string().optional(),
    includeRelocation: z.string().optional(),
    ageMin: z.string().optional(),
    ageMax: z.string().optional(),
    educationLevel: z.string().optional(),
    profession: z.string().optional(),
    practicingLevel: z.enum(['ALWAYS_PRAYING', 'USUALLY_PRAYING', 'SOMETIMES_PRAYING', 'REVERT_LEARNING']).optional(),
  }),
});
