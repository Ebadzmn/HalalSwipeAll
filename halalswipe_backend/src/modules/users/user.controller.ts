import { Response } from 'express';
import { UserService } from './user.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';

const userService = new UserService();

export class UserController {
  static getMe = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const user = await userService.getMe(req.user!.id);
    ResponseBuilder.success(res, user, 'Current user profile fetched');
  };

  static updateMe = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await userService.updateMe(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'User updated successfully');
  };
}
