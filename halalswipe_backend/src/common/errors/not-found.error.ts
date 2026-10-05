import { AppError } from './app.error';
import { HttpStatus } from '../constants/http-status';
import { ErrorCodes } from '../constants/error-codes';

export class NotFoundError extends AppError {
  constructor(message = 'Resource not found', errorCode: string = ErrorCodes.RESOURCE_NOT_FOUND) {
    super(message, HttpStatus.NOT_FOUND, errorCode);
  }
}
