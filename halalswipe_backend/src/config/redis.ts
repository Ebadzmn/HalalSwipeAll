import Redis from 'ioredis';
import { env } from './env.config';
import { logger } from './logger';

export const redis = new Redis({
  host: env.REDIS_HOST,
  port: Number(env.REDIS_PORT),
  password: env.REDIS_PASSWORD || undefined,
  lazyConnect: true,
  maxRetriesPerRequest: 1,
});

redis.on('connect', () => {
  logger.info('⚡ Redis client connected');
});

redis.on('error', (err) => {
  logger.warn('⚠️ Redis connection notice:', err.message);
});

export const connectRedis = async (): Promise<void> => {
  try {
    await redis.connect();
  } catch (error) {
    logger.warn('⚠️ Redis not reachable, continuing in fallback mode.');
  }
};
