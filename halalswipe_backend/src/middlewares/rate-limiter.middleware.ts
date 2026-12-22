import rateLimit from 'express-rate-limit';
import { HttpStatus } from '../common/constants/http-status';

export const apiRateLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 600, // Limit each real client IP (via trust proxy) to 600 requests per 15 min
  standardHeaders: true,
  legacyHeaders: false,
  skip: (req) => req.path.startsWith('/api/v1/admin') || req.path === '/health',
  message: {
    success: false,
    statusCode: HttpStatus.TOO_MANY_REQUESTS,
    message: 'Too many requests from this IP, please try again later.',
  },
});

export const authRateLimiter = rateLimit({
  windowMs: 10 * 60 * 1000, // 10 minutes
  max: 15, // Limit auth attempts to 15 per 10 minutes
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    statusCode: HttpStatus.TOO_MANY_REQUESTS,
    message: 'Too many authentication attempts, please try again after 10 minutes.',
  },
});

/** Public Barakah Room Wali OTP endpoints (separate budget from login/forgot-password). */
export const waliOtpRateLimiter = rateLimit({
  windowMs: 10 * 60 * 1000,
  max: 15,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    statusCode: HttpStatus.TOO_MANY_REQUESTS,
    message: 'Too many verification attempts, please try again after 10 minutes.',
  },
});
