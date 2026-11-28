import mongoose from 'mongoose';
import {
  SafetyReport,
  UserBlock,
  UmmahPost,
  UmmahComment,
  User,
  Profile,
  ISafetyReportSnapshot,
} from '../../database/models';

export class SafetyService {
  async reportUser(
    reporterId: string,
    reportedId?: string,
    reason?: string,
    description?: string,
    targetType?: 'USER' | 'POST' | 'COMMENT',
    targetPostId?: string,
    targetCommentId?: string,
  ) {
    let resolvedReportedId =
      reportedId && mongoose.Types.ObjectId.isValid(reportedId) ? reportedId : undefined;
    let resolvedPostId =
      targetPostId && mongoose.Types.ObjectId.isValid(targetPostId) ? targetPostId : undefined;
    const resolvedCommentId =
      targetCommentId && mongoose.Types.ObjectId.isValid(targetCommentId)
        ? targetCommentId
        : undefined;

    const snapshot: ISafetyReportSnapshot = {};

    // Server-side resolution & immutable snapshot for Comment reports
    if (resolvedCommentId) {
      const comment = await UmmahComment.findById(resolvedCommentId).lean();
      if (comment) {
        snapshot.commentContent = comment.content;
        snapshot.isAnonymous = Boolean(comment.isAnonymous);
        if (!resolvedReportedId && comment.userId) {
          resolvedReportedId = comment.userId.toString();
        }
        if (!resolvedPostId && comment.postId) {
          resolvedPostId = comment.postId.toString();
        }
      }
    }

    // Server-side resolution & immutable snapshot for Post reports
    if (resolvedPostId) {
      const post = await UmmahPost.findById(resolvedPostId).lean();
      if (post) {
        snapshot.postTitle = post.title;
        snapshot.postContent = post.content;
        snapshot.postCategory = post.category;
        if (snapshot.isAnonymous === undefined) {
          snapshot.isAnonymous = Boolean(post.isAnonymous);
        }
        if (!resolvedReportedId && post.userId) {
          resolvedReportedId = post.userId.toString();
        }
      }
    }

    // Capture reported user's name & email snapshot so moderation retains context even after deletion
    if (resolvedReportedId) {
      const [reportedUser, reportedProfile] = await Promise.all([
        User.findById(resolvedReportedId).select('email').lean(),
        Profile.findOne({ userId: resolvedReportedId }).select('fullName').lean(),
      ]);
      if (reportedProfile?.fullName) snapshot.reportedName = reportedProfile.fullName;
      if (reportedUser?.email) snapshot.reportedEmail = reportedUser.email;
    }

    const inferredTargetType: 'USER' | 'POST' | 'COMMENT' =
      targetType || (resolvedCommentId ? 'COMMENT' : resolvedPostId ? 'POST' : 'USER');

    return SafetyReport.create({
      reporterId,
      reportedId: resolvedReportedId,
      reason: reason || 'INAPPROPRIATE_CONTENT',
      description,
      targetType: inferredTargetType,
      targetPostId: resolvedPostId,
      targetCommentId: resolvedCommentId,
      targetSnapshot: Object.keys(snapshot).length > 0 ? snapshot : undefined,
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
