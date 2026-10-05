import admin from 'firebase-admin';
import { env } from './env.config';
import { logger } from './logger';
import fs from 'fs';

export const initializeFirebase = (): void => {
  try {
    if (env.FIREBASE_SERVICE_ACCOUNT_PATH && fs.existsSync(env.FIREBASE_SERVICE_ACCOUNT_PATH)) {
      const serviceAccount = JSON.parse(
        fs.readFileSync(env.FIREBASE_SERVICE_ACCOUNT_PATH, 'utf8'),
      );
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
      logger.info('🔥 Firebase Admin SDK initialized successfully');
    } else {
      logger.info('ℹ️ Firebase service account not found, push notifications mock-enabled.');
    }
  } catch (error) {
    logger.warn('⚠️ Firebase Admin SDK initialization skipped:', error);
  }
};

export const firebaseAdmin = admin;
