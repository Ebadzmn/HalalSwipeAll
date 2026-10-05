import { SafetyReport, UserBlock } from '../../database/models';

export class SafetyService {
  async reportUser(reporterId: string, reportedId: string, reason: string, description?: string) {
    return SafetyReport.create({
      reporterId,
      reportedId,
      reason,
      description,
    });
  }

  async blockUser(blockerId: string, blockedId: string) {
    return UserBlock.findOneAndUpdate(
      { blockerId, blockedId },
      { blockerId, blockedId },
      { upsert: true, new: true },
    );
  }

  async unblockUser(blockerId: string, blockedId: string) {
    return UserBlock.deleteMany({
      blockerId,
      blockedId,
    });
  }

  async getBlockedUsers(userId: string) {
    return UserBlock.find({ blockerId: userId }).populate('blockedId', 'email');
  }
}
