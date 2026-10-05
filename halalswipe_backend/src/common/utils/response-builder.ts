import { Response } from 'express';
import { ApiResponse } from '../interfaces/api-response.interface';
import { HttpStatus, HttpStatusCode } from '../constants/http-status';

export class ResponseBuilder {
  static success<T>(
    res: Response,
    data?: T,
    message = 'Request successful',
    statusCode: HttpStatusCode = HttpStatus.OK,
    meta?: any,
  ): Response {
    const payload: ApiResponse<T> = {
      success: true,
      statusCode,
      message,
      data,
      meta,
    };
    return res.status(statusCode).json(payload);
  }

  static created<T>(res: Response, data: T, message = 'Resource created successfully'): Response {
    return this.success(res, data, message, HttpStatus.CREATED);
  }

  static error(
    res: Response,
    message = 'An error occurred',
    statusCode: HttpStatusCode = HttpStatus.INTERNAL_SERVER_ERROR,
    errors?: any,
  ): Response {
    const payload: ApiResponse = {
      success: false,
      statusCode,
      message,
      errors,
    };
    return res.status(statusCode).json(payload);
  }
}
