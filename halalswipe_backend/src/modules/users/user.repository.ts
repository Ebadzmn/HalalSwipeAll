import { User, IUser } from '../../database/models';

export class UserRepository {
  async findById(id: string): Promise<IUser | null> {
    return User.findById(id);
  }

  async update(id: string, data: Partial<IUser>): Promise<IUser | null> {
    return User.findByIdAndUpdate(id, data, { new: true });
  }

  async addDeviceToken(id: string, token: string): Promise<void> {
    await User.findByIdAndUpdate(id, {
      $addToSet: { deviceTokens: token },
    });
  }
}
