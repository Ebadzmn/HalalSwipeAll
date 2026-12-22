import { AppError } from './app.error';
import { HttpStatus } from '../constants/http-status';
import { ErrorCodes } from '../constants/error-codes';

export class TooManyRequestsError extends AppError {
  constructor(message = 'Too many requests', errorCode: string = ErrorCodes.RATE_LIMIT_EXCEEDED, errors?: any) {
    super(message, HttpStatus.TOO_MANY_REQUESTS, errorCode, errors);
  }
}
