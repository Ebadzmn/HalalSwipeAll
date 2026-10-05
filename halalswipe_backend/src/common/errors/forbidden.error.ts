import { AppError } from './app.error';
import { HttpStatus } from '../constants/http-status';
import { ErrorCodes } from '../constants/error-codes';

export class ForbiddenError extends AppError {
  constructor(message = 'Access forbidden', errorCode: string = ErrorCodes.UNAUTHORIZED_ACCESS) {
    super(message, HttpStatus.FORBIDDEN, errorCode);
  }
}
