import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { env } from './config/env.config';
import { loggingMiddleware } from './middlewares/logging.middleware';
import { errorMiddleware } from './middlewares/error.middleware';
import { apiRateLimiter } from './middlewares/rate-limiter.middleware';
import { ResponseBuilder } from './common/utils/response-builder';

// Route Imports
import { authRoutes } from './modules/auth/auth.routes';
import { userRoutes } from './modules/users/user.routes';
import { profileRoutes } from './modules/profile/profile.routes';
import { matchingRoutes } from './modules/matching/matching.routes';
import { roadmapRoutes } from './modules/roadmap/roadmap.routes';
import { chatRoutes } from './modules/chat/chat.routes';
import { azuraRoutes } from './modules/azura/azura.routes';
import { readinessRoutes } from './modules/readiness/readiness.routes';
import { ummahRoutes } from './modules/ummah/ummah.routes';
import { mediaRoutes } from './modules/media/media.routes';
import { notificationRoutes } from './modules/notifications/notification.routes';
import { safetyRoutes } from './modules/safety/safety.routes';
import { callRoutes } from './modules/call/call.routes';
import { adminRoutes } from './modules/admin/admin.routes';

import path from 'path';

const app: Application = express();

// Security & Core Middlewares
app.use(helmet({ crossOriginResourcePolicy: { policy: "cross-origin" } }));
app.use(
  cors({
    origin: env.CORS_ORIGIN || '*',
    credentials: true,
  }),
);
app.use(express.json({ limit: '25mb' }));
app.use(express.urlencoded({ extended: true, limit: '25mb' }));
app.use('/uploads', express.static(path.join(process.cwd(), 'uploads')));
app.use(loggingMiddleware);

// Global Rate Limiter
app.use(apiRateLimiter);

// Health Check Endpoint
app.get('/health', (_req: Request, res: Response) => {
  ResponseBuilder.success(res, { status: 'UP', timestamp: new Date() }, 'HalalSwipe API is active & healthy');
});

// Register Module Routes under API prefix
const prefix = env.API_PREFIX;
app.use(`${prefix}/auth`, authRoutes);
app.use(`${prefix}/users`, userRoutes);
app.use(`${prefix}/profile`, profileRoutes);
app.use(`${prefix}/matching`, matchingRoutes);
app.use(`${prefix}/roadmap`, roadmapRoutes);
app.use(`${prefix}/chat`, chatRoutes);
app.use(`${prefix}/azura`, azuraRoutes);
app.use(`${prefix}/readiness`, readinessRoutes);
app.use(`${prefix}/ummah`, ummahRoutes);
app.use(`${prefix}/media`, mediaRoutes);
app.use(`${prefix}/notifications`, notificationRoutes);
app.use(`${prefix}/safety`, safetyRoutes);
app.use(`${prefix}/calls`, callRoutes);
app.use(`${prefix}/admin`, adminRoutes);

// Global Error Handler (must be last)
app.use(errorMiddleware);

export { app };
