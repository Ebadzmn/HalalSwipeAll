import { Request, Response } from 'express';
import { AuthService } from './auth.service';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { HttpStatus } from '../../common/constants/http-status';

const authService = new AuthService();

export class AuthController {
  static register = async (req: Request, res: Response): Promise<void> => {
    const result = await authService.register(req.body);
    ResponseBuilder.success(res, result, 'User registered successfully', HttpStatus.CREATED);
  };

  static login = async (req: Request, res: Response): Promise<void> => {
    const result = await authService.login(req.body);
    ResponseBuilder.success(res, result, 'Logged in successfully');
  };

  static refreshToken = async (req: Request, res: Response): Promise<void> => {
    const tokens = await authService.refreshToken(req.body.refreshToken);
    ResponseBuilder.success(res, tokens, 'Tokens refreshed successfully');
  };

  static logout = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    if (req.user?.id) {
      await authService.logout(req.user.id);
    }
    ResponseBuilder.success(res, null, 'Logged out successfully');
  };

  static forgotPassword = async (req: Request, res: Response): Promise<void> => {
    const result = await authService.forgotPassword(req.body.email);
    ResponseBuilder.success(res, result, 'If this email is registered, a reset code has been sent');
  };

  static verifyResetOtp = async (req: Request, res: Response): Promise<void> => {
    const result = await authService.verifyResetOtp(req.body.email, req.body.otp);
    ResponseBuilder.success(res, result, 'Code verified');
  };

  static resetPassword = async (req: Request, res: Response): Promise<void> => {
    await authService.resetPassword(req.body.resetToken, req.body.newPassword);
    ResponseBuilder.success(res, null, 'Password reset successfully');
  };
}
