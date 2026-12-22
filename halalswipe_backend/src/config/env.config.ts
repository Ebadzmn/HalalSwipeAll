import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const envSchema = z.object({
  PORT: z.string().default('5000'),
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  API_PREFIX: z.string().default('/api/v1'),
  CORS_ORIGIN: z.string().default('*'),

  MONGODB_URI: z.string().default('mongodb://localhost:27017/halalswipe_db'),

  REDIS_HOST: z.string().default('localhost'),
  REDIS_PORT: z.string().default('6379'),
  REDIS_PASSWORD: z.string().optional(),

  JWT_ACCESS_SECRET: z.string().default('default_jwt_access_secret_key_123'),
  JWT_ACCESS_EXPIRES_IN: z.string().default('6d'),
  JWT_REFRESH_SECRET: z.string().default('default_jwt_refresh_secret_key_123'),
  JWT_REFRESH_EXPIRES_IN: z.string().default('30d'),

  AWS_ACCESS_KEY_ID: z.string().optional(),
  AWS_SECRET_ACCESS_KEY: z.string().optional(),
  AWS_REGION: z.string().default('us-east-1'),
  AWS_S3_BUCKET_NAME: z.string().default('halalswipe-media'),

  FIREBASE_SERVICE_ACCOUNT_PATH: z.string().optional(),

  AGORA_APP_ID: z.string().optional(),
  AGORA_APP_CERTIFICATE: z.string().optional(),

  OPENAI_API_KEY: z.string().optional(),
  GEMINI_API_KEY: z.string().optional(),
  GEMINI_MODEL: z.string().default('gemini-3.1-flash-lite'),

  /** Azura AI replies each user may receive per UTC day. */
  AZURA_DAILY_LIMIT: z.coerce.number().int().positive().default(20),

  APP_WEB_URL: z.string().default('https://app.halalswipe.com'),
  // Public base URL where the backend serves the Wali join page (/barakah-room/join).
  WALI_JOIN_BASE_URL: z.string().optional(),
  BARAKAH_REMINDER_JOB_ENABLED: z
    .string()
    .default('true')
    .transform((v) => v !== 'false'),
  RESEND_API_KEY: z.string().optional(),
  SMTP_HOST: z.string().optional(),
  SMTP_PORT: z.string().default('587'),
  SMTP_SECURE: z.enum(['true', 'false']).default('false'), // true for port 465
  SMTP_USER: z.string().optional(),
  SMTP_PASS: z.string().optional(),
  // Inactivity policy (days). Everything is configurable, nothing is hard-coded in logic.
  INACTIVE_PUSH_DAYS: z.coerce.number().default(7),
  INACTIVE_EMAIL_DAYS: z.coerce.number().default(14),
  INACTIVE_DEMOTE_DAYS: z.coerce.number().default(14),
  INACTIVE_HIDE_DAYS: z.coerce.number().default(30),
  MATCH_STALL_DAYS: z.coerce.number().default(14),
  INACTIVITY_JOB_ENABLED: z.enum(['true', 'false']).default('true'),
  INACTIVITY_JOB_CRON: z.string().default('0 10 * * *'),
  READINESS_RETAKE_DAYS: z.coerce.number().default(30),
  EMAIL_FROM: z.string().default('HalalSwipe <noreply@halalswipe.com>'),
});

const parseEnv = () => {
  const result = envSchema.safeParse(process.env);
  if (!result.success) {
    console.error('❌ Environment Variable Validation Errors:', result.error.format());
    process.exit(1);
  }
  return result.data;
};

export const env = parseEnv();
