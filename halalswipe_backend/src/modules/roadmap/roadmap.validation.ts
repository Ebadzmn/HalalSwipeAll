import { z } from 'zod';

export const stageApproveSchema = z.object({
  body: z.object({
    stage: z.enum([
      'STAGE_1_INTRO',
      'STAGE_2_VALUES',
      'STAGE_3_LIFESTYLE',
      'STAGE_4_DEEP_TOPICS',
      'STAGE_5_WALI_INVOLVEMENT',
      'STAGE_6_FAMILY_MEETING',
      'STAGE_7_FINAL_COMMITMENT',
    ]),
    notes: z.string().optional(),
  }),
});

export const scheduleMeetingSchema = z.object({
  body: z.object({
    matchId: z.string().uuid(),
    scheduledAt: z.string().refine((val) => !isNaN(Date.parse(val)), {
      message: 'Invalid meeting timestamp',
    }),
    durationMin: z.number().min(15).max(120).default(30),
  }),
});
