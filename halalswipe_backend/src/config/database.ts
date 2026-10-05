import mongoose from 'mongoose';
import { env } from './env.config';
import { logger } from './logger';

export const connectDatabase = async (): Promise<void> => {
  try {
    const uri = env.MONGODB_URI;
    await mongoose.connect(uri);
    logger.info('🍃 MongoDB connected successfully via Mongoose');
  } catch (error) {
    logger.warn('⚠️ MongoDB connection warning (running in detached mode for local setup):', error);
  }
};

export const disconnectDatabase = async (): Promise<void> => {
  await mongoose.disconnect();
  logger.info('🍃 MongoDB disconnected');
};
