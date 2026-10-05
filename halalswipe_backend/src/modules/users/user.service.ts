import { UserRepository } from './user.repository';
import { NotFoundError } from '../../common/errors/not-found.error';

const userRepo = new UserRepository();

export class UserService {
  async getMe(userId: string) {
    const user = await userRepo.findById(userId);
    if (!user) {
      throw new NotFoundError('User not found');
    }
    const { passwordHash: _, refreshToken: __, ...sanitizedUser } = user as any;
    return sanitizedUser;
  }

  async updateMe(userId: string, data: { phoneNumber?: string; deviceToken?: string }) {
    if (data.deviceToken) {
      await userRepo.addDeviceToken(userId, data.deviceToken);
    }
    return userRepo.update(userId, {
      ...(data.phoneNumber ? { phoneNumber: data.phoneNumber } : {}),
    });
  }
}
