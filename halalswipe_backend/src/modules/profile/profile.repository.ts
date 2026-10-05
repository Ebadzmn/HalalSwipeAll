import { Profile, IProfile } from '../../database/models';

export class ProfileRepository {
  async findByUserId(userId: string): Promise<IProfile | null> {
    return Profile.findOne({ userId }).populate('waliId', 'email phoneNumber role');
  }

  async findByIdOrUserId(idOrUserId: string): Promise<IProfile | null> {
    return Profile.findOne({
      $or: [{ _id: idOrUserId }, { userId: idOrUserId }],
    }).populate('waliId', 'email phoneNumber role');
  }

  async updateByUserId(userId: string, data: Partial<IProfile>): Promise<IProfile | null> {
    return Profile.findOneAndUpdate({ userId }, data, { new: true, upsert: true });
  }
}
