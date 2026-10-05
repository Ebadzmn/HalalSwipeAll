import { AppError } from './app.error';
import { HttpStatus } from '../constants/http-status';
import { ErrorCodes } from '../constants/error-codes';

export class BadRequestError extends AppError {
  constructor(message = 'Bad Request', errorCode: string = ErrorCodes.VALIDATION_ERROR, errors?: any) {
    super(message, HttpStatus.BAD_REQUEST, errorCode, errors);
  }
}
