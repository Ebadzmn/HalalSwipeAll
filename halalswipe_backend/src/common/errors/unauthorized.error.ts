import { AppError } from './app.error';
import { HttpStatus } from '../constants/http-status';
import { ErrorCodes } from '../constants/error-codes';

export class UnauthorizedError extends AppError {
  constructor(message = 'Unauthorized access', errorCode: string = ErrorCodes.UNAUTHORIZED_ACCESS) {
    super(message, HttpStatus.UNAUTHORIZED, errorCode);
  }
}
