import { z } from 'zod';

export const stageApproveSchema = z.object({
  body: z.object({
    stage: z.string().min(1),
    notes: z.string().optional(),
    timeline: z.string().optional(),
  }),
});

export const toggleTopicSchema = z.object({
  body: z.object({
    topic: z.enum([
      'deen',
      'children',
      'finances',
      'family',
      'livingArrangements',
      'career',
      'conflict',
      'expectations',
    ]),
  }),
});

export const submitReflectionSchema = z.object({
  body: z.object({
    nikahTimeline: z.enum(['readyNow', 'within6Months', 'within1Year', 'stillFiguringItOut']).optional(),
    intentAnswer: z.enum(['continue', 'need_more_time', 'not_aligned']).optional(),
    isReadyForFamily: z.boolean().optional(),
    notes: z.string().max(500).optional(),
  }),
});

export const pauseRoadmapSchema = z.object({
  body: z.object({
    reason: z.string().max(300).optional(),
  }),
});

export const scheduleMeetingSchema = z.object({
  body: z.object({
    matchId: z.string().min(1),
    scheduledAt: z.string().refine((val) => !isNaN(Date.parse(val)), {
      message: 'Invalid meeting timestamp',
    }),
    durationMin: z.number().min(15).max(120).default(30),
    waliName: z.string().min(2).optional(),
    waliRelationship: z.enum(['Father', 'Brother', 'Uncle', 'Guardian', 'Other']).optional(),
    agendaNote: z.string().max(500).optional(),
  }),
});

