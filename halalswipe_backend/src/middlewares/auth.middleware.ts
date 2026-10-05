import { Response, NextFunction } from 'express';
import { JwtUtil } from '../common/utils/jwt.util';
import { UnauthorizedError } from '../common/errors/unauthorized.error';
import { AuthenticatedRequest } from '../common/interfaces/authenticated-request.interface';
import { ErrorCodes } from '../common/constants/error-codes';

export const authMiddleware = (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction,
): void => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    throw new UnauthorizedError('Authorization token is required', ErrorCodes.UNAUTHORIZED_ACCESS);
  }

  const token = authHeader.split(' ')[1];

  try {
    const payload = JwtUtil.verifyAccessToken(token);
    req.user = payload;
    next();
  } catch (error: any) {
    if (error.name === 'TokenExpiredError') {
      throw new UnauthorizedError('Session expired. Please log in again', ErrorCodes.TOKEN_EXPIRED);
    }
    throw new UnauthorizedError('Invalid access token', ErrorCodes.INVALID_TOKEN);
  }
};
