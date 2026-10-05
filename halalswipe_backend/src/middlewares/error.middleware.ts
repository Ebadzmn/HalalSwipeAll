import { Request, Response, NextFunction } from 'express';
import { AppError } from '../common/errors/app.error';
import { HttpStatus } from '../common/constants/http-status';
import { logger } from '../config/logger';
import { env } from '../config/env.config';

export const errorMiddleware = (
  err: Error | AppError,
  req: Request,
  res: Response,
  _next: NextFunction,
): void => {
  logger.error(`[Error Middleware] ${req.method} ${req.originalUrl}:`, err);

  if (err instanceof AppError) {
    res.status(err.statusCode).json({
      success: false,
      statusCode: err.statusCode,
      errorCode: err.errorCode,
      message: err.message,
      errors: err.errors,
      stack: env.NODE_ENV === 'development' ? err.stack : undefined,
    });
    return;
  }

  // Handle generic / unexpected unhandled errors
  res.status(HttpStatus.INTERNAL_SERVER_ERROR).json({
    success: false,
    statusCode: HttpStatus.INTERNAL_SERVER_ERROR,
    errorCode: 'INTERNAL_SERVER_ERROR',
    message: 'Something went wrong on the server',
    stack: env.NODE_ENV === 'development' ? err.stack : undefined,
  });
};
