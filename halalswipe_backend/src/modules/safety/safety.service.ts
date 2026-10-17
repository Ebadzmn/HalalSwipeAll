import { SafetyReport, UserBlock } from '../../database/models';

export class SafetyService {
  async reportUser(
    reporterId: string,
    reportedId?: string,
    reason?: string,
    description?: string,
    targetType: 'USER' | 'POST' | 'COMMENT' = 'USER',
    targetPostId?: string,
    targetCommentId?: string,
  ) {
    return SafetyReport.create({
      reporterId,
      reportedId: reportedId || undefined,
      reason: reason || 'INAPPROPRIATE_CONTENT',
      description,
      targetType,
      targetPostId: targetPostId || undefined,
      targetCommentId: targetCommentId || undefined,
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
