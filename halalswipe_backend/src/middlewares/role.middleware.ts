import { Response, NextFunction } from 'express';
import { AuthenticatedRequest } from '../common/interfaces/authenticated-request.interface';
import { ForbiddenError } from '../common/errors/forbidden.error';

export const roleMiddleware = (allowedRoles: string[]) => {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction): void => {
    if (!req.user || !allowedRoles.includes(req.user.role)) {
      throw new ForbiddenError('You do not have permission to access this resource');
    }
    next();
  };
};
