import { Response, NextFunction } from 'express';
import { JwtUtil } from '../common/utils/jwt.util';
import { UnauthorizedError } from '../common/errors/unauthorized.error';
import { AuthenticatedRequest } from '../common/interfaces/authenticated-request.interface';
import { ErrorCodes } from '../common/constants/error-codes';
import { User } from '../database/models';
import { touchActivity } from '../common/utils/activity.util';

export const authMiddleware = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction,
): Promise<void> => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next(new UnauthorizedError('Authorization token is required', ErrorCodes.UNAUTHORIZED_ACCESS));
  }

  const token = authHeader.split(' ')[1];

  try {
    const payload = JwtUtil.verifyAccessToken(token);
    const user = await User.findById(payload.id).select('_id role email');
    if (!user) {
      return next(new UnauthorizedError('User account not found or has been deleted', ErrorCodes.UNAUTHORIZED_ACCESS));
    }
    req.user = payload;
    touchActivity(String(user._id));
    next();
  } catch (error: any) {
    if (error instanceof UnauthorizedError) {
      return next(error);
    }
    if (error.name === 'TokenExpiredError') {
      return next(new UnauthorizedError('Session expired. Please log in again', ErrorCodes.TOKEN_EXPIRED));
    }
    return next(new UnauthorizedError('Invalid access token', ErrorCodes.INVALID_TOKEN));
  }
};
