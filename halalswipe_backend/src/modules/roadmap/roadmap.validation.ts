import { z } from 'zod';

export const respondRoadmapStartSchema = z.object({
  body: z.object({
    action: z.enum(['ACCEPT', 'DECLINE']),
  }),
});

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
    waliName: z.string().min(2).nullish(),
    waliRelationship: z.enum(['Father', 'Brother', 'Uncle', 'Guardian', 'Other']).nullish(),
    waliEmail: z.string().email('Valid Wali email is required').nullish(),
    agendaNote: z.string().max(500).nullish(),
  }),
});

export const inviteWaliSchema = z.object({
  params: z.object({
    meetingId: z.string().min(1),
  }),
  body: z.object({
    waliEmail: z.string().email('Valid Wali email is required'),
    waliName: z.string().min(2).optional(),
    waliRelationship: z.enum(['Father', 'Brother', 'Uncle', 'Guardian', 'Other']).optional(),
  }),
});

export const requestWaliOtpSchema = z.object({
  body: z.object({
    inviteToken: z.string().min(16, 'Invalid invite token'),
  }),
});

export const verifyWaliOtpSchema = z.object({
  body: z.object({
    inviteToken: z.string().min(16, 'Invalid invite token'),
    otp: z.string().regex(/^\d{6}$/, 'OTP must be 6 digits'),
  }),
});


export const submitTopicAnswersSchema = z.object({
  body: z.object({
    answers: z.record(z.string(), z.number().int().min(0).max(5)),
    note: z.string().max(500).optional(),
  }),
});
