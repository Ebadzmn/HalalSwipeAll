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
