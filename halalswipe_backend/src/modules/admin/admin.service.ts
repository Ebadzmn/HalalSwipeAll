import {
  User,
  Profile,
  Match,
  SafetyReport,
  UmmahPost,
  UmmahComment,
  UmmahResource,
  VerificationStatus,
  Swipe,
  Message,
  UserBlock,
  BarakahMeeting,
  RoadmapProgress,
  AzuraSession,
  AzuraSettings,
  AzuraUsage,
} from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { ForbiddenError } from '../../common/errors/forbidden.error';
import mongoose from 'mongoose';

import { NotificationService } from '../notifications/notification.service';
import { calculateAge, formatProfileLocation } from '../../common/utils/profile-fields';

const notifService = new NotificationService();

export class AdminService {
  private async getExcludedRoleUserIds(): Promise<mongoose.Types.ObjectId[]> {
    const nonStandardUsers = await User.find({
      role: { $in: ['ADMIN', 'MODERATOR', 'WALI'] },
    })
      .select('_id')
      .lean();
    return nonStandardUsers.map((u) => u._id as mongoose.Types.ObjectId);
  }

  async getDashboardStats() {
    const excludedIds = await this.getExcludedRoleUserIds();
    const profileScope = excludedIds.length > 0 ? { userId: { $nin: excludedIds } } : {};

    const [
      totalUsers,
      maleUsers,
      femaleUsers,
      activeMatches,
      pendingVerifications,
      pendingReports,
      todaySignups,
    ] = await Promise.all([
      User.countDocuments({ role: 'USER' }),
      Profile.countDocuments({ ...profileScope, gender: 'MALE' }),
      Profile.countDocuments({ ...profileScope, gender: 'FEMALE' }),
      Match.countDocuments({ status: 'ACTIVE' }),
      Profile.countDocuments({ ...profileScope, verificationStatus: 'PENDING_REVIEW' }),
      SafetyReport.countDocuments({ status: 'PENDING' }),
      User.countDocuments({
        role: 'USER',
        createdAt: { $gte: new Date(new Date().setHours(0, 0, 0, 0)) },
      }),
    ]);

    return {
      totalUsers,
      maleUsers,
      femaleUsers,
      activeMatches,
      pendingVerifications,
      pendingReports,
      todaySignups,
    };
  }

  async getPendingVerifications(status?: string) {
    const excludedIds = await this.getExcludedRoleUserIds();
    const query: any = excludedIds.length > 0 ? { userId: { $nin: excludedIds } } : {};
    if (status && status !== 'ALL') {
      query.verificationStatus = status;
    } else if (!status) {
      query.verificationStatus = 'PENDING_REVIEW';
    } else {
      query.verificationStatus = { $in: ['PENDING_REVIEW', 'APPROVED', 'REJECTED'] };
    }

    const profiles = await Profile.find(query)
      .populate('userId', 'email phoneNumber createdAt isVerified')
      .sort({ verificationSubmittedAt: -1, updatedAt: -1 })
      .lean();

    return profiles.map((p: any) => ({
      _id: p._id,
      userId: p.userId?._id || p.userId,
      email: p.userId?.email,
      phoneNumber: p.userId?.phoneNumber,
      isVerified: p.userId?.isVerified ?? false,
      fullName: p.fullName,
      gender: p.gender,
      dateOfBirth: p.dateOfBirth,
      age: calculateAge(p.dateOfBirth),
      city: p.city,
      country: p.country,
      location: formatProfileLocation(p),
      photos: p.photos,
      idDocumentType: p.idDocumentType || 'DRIVERS_LICENSE',
      idIssuingCountry: p.idIssuingCountry || 'US',
      nidNumber: p.nidNumber,
      nidFrontImage: p.nidFrontImage,
      nidBackImage: p.nidBackImage,
      liveSelfieImage: p.liveSelfieImage,
      verificationStatus: p.verificationStatus || 'PENDING_REVIEW',
      verificationSubmittedAt: p.verificationSubmittedAt,
      verificationReviewedAt: p.verificationReviewedAt,
      rejectionReason: p.rejectionReason,
      waliName: p.waliName,
      waliRelationship: p.waliRelationship,
      waliPhone: p.waliPhone,
    }));
  }

  async reviewVerification(adminUserId: string, targetUserId: string, decision: 'APPROVED' | 'REJECTED', rejectionReason?: string) {
    let profile = await Profile.findOne({ userId: targetUserId });
    if (!profile) {
      profile = await Profile.findById(targetUserId);
    }
    if (!profile) {
      throw new NotFoundError('User profile not found');
    }

    profile.verificationStatus = decision;
    profile.verificationReviewedAt = new Date();
    profile.verificationReviewedBy = new mongoose.Types.ObjectId(adminUserId);

    if (decision === 'APPROVED') {
      profile.isSelfieVerified = true;
      profile.rejectionReason = undefined;
      // Auto enable in discovery if profile is completed
      profile.showInDiscovery = true;
      await User.findByIdAndUpdate(profile.userId, { isVerified: true });
    } else {
      profile.isSelfieVerified = false;
      profile.rejectionReason = rejectionReason || 'Verification documents could not be validated.';
      await User.findByIdAndUpdate(profile.userId, { isVerified: false });
    }

    await profile.save();

    // Send push notification to user app if token available
    try {
      if (decision === 'APPROVED') {
        await notifService.sendPushNotification(
          profile.userId.toString(),
          'Identity Verified! 🎉',
          'Alhamdulillah! Your identity has been verified. You can now explore matches in discovery.',
          { type: 'VERIFICATION_APPROVED' }
        );
      } else {
        await notifService.sendPushNotification(
          profile.userId.toString(),
          'Identity Verification Update',
          `Your verification request was rejected: ${profile.rejectionReason}`,
          { type: 'VERIFICATION_REJECTED' }
        );
      }
    } catch {
      // Don't fail the API call if push notification fails
    }

    return profile;
  }

  async getUsers(params: { search?: string; gender?: string; role?: string; page?: number; limit?: number }) {
    const page = Number(params.page) || 1;
    const limit = Number(params.limit) || 20;
    const skip = (page - 1) * limit;

    const excludedIds = await this.getExcludedRoleUserIds();
    const query: any = excludedIds.length > 0 ? { userId: { $nin: excludedIds } } : {};
    if (params.gender && params.gender !== 'ALL') {
      query.gender = params.gender;
    }
    if (params.search) {
      query.$or = [
        { fullName: { $regex: params.search, $options: 'i' } },
        { city: { $regex: params.search, $options: 'i' } },
      ];
    }

    const [profiles, total] = await Promise.all([
      Profile.find(query)
        .populate('userId', 'email role isVerified createdAt')
        .skip(skip)
        .limit(limit)
        .sort({ createdAt: -1 })
        .lean(),
      Profile.countDocuments(query),
    ]);

    const formatted = profiles.map((p: any) => ({
      _id: p.userId?._id,
      email: p.userId?.email,
      role: p.userId?.role,
      isVerified: p.userId?.isVerified,
      createdAt: p.createdAt,
      profile: {
        ...p,
        age: calculateAge(p.dateOfBirth),
        location: formatProfileLocation(p) || p.location,
      },
    }));

    return { users: formatted, total };
  }

  async getReports(status?: string) {
    const query: any = {};
    if (status) query.status = status;
    const reports = await SafetyReport.find(query)
      .populate('reporterId', 'email role')
      .populate('reportedId', 'email role')
      .populate({
        path: 'targetPostId',
        select: 'title content category userId isAnonymous likesCount commentsCount createdAt status',
        populate: { path: 'userId', select: 'email role' },
      })
      .populate({
        path: 'targetCommentId',
        select: 'content postId userId isAnonymous createdAt status',
        populate: { path: 'userId', select: 'email role' },
      })
      .sort({ createdAt: -1 })
      .lean();

    // Enrich reporter and reported users with their Profile fullName
    const userIds = new Set<string>();
    for (const r of reports as any[]) {
      if (r.reporterId?._id) userIds.add(r.reporterId._id.toString());
      if (r.reportedId?._id) userIds.add(r.reportedId._id.toString());
      if (r.targetPostId?.userId?._id) userIds.add(r.targetPostId.userId._id.toString());
      if (r.targetCommentId?.userId?._id) userIds.add(r.targetCommentId.userId._id.toString());
    }

    const profiles =
      userIds.size > 0
        ? await Profile.find({ userId: { $in: Array.from(userIds) } })
            .select('userId fullName')
            .lean()
        : [];
    const nameMap = new Map(profiles.map((p) => [p.userId.toString(), p.fullName]));

    return reports.map((r: any) => {
      if (r.reporterId?._id) {
        r.reporterId.fullName = nameMap.get(r.reporterId._id.toString());
      }
      if (r.reportedId?._id) {
        r.reportedId.fullName = nameMap.get(r.reportedId._id.toString());
      }
      if (r.targetPostId?.userId?._id) {
        r.targetPostId.userId.fullName = nameMap.get(r.targetPostId.userId._id.toString());
      }
      if (r.targetCommentId?.userId?._id) {
        r.targetCommentId.userId.fullName = nameMap.get(r.targetCommentId.userId._id.toString());
      }
      return r;
    });
  }

  async resolveReport(reportId: string, status: string, adminId?: string, actionTaken?: string) {
    const update: any = { status, reviewedAt: new Date() };
    if (adminId) update.reviewedBy = adminId;
    if (actionTaken) update.actionTaken = actionTaken;
    return SafetyReport.findByIdAndUpdate(reportId, update, { new: true });
  }

  async deletePostAdmin(postId: string) {
    const post = await UmmahPost.findById(postId);
    if (!post) {
      throw new NotFoundError('Post not found');
    }

    await Promise.all([
      UmmahPost.findByIdAndDelete(postId),
      UmmahComment.deleteMany({ postId }),
      SafetyReport.updateMany(
        { targetPostId: postId },
        { status: 'RESOLVED', actionTaken: 'POST_DELETED', reviewedAt: new Date() },
      ),
    ]);

    return { message: 'Discussion post and all associated comments deleted successfully' };
  }

  async deleteCommentAdmin(commentId: string) {
    const comment = await UmmahComment.findById(commentId);
    if (!comment) {
      throw new NotFoundError('Comment not found');
    }

    await Promise.all([
      UmmahComment.findByIdAndDelete(commentId),
      UmmahPost.findByIdAndUpdate(comment.postId, { $inc: { commentsCount: -1 } }),
      SafetyReport.updateMany(
        { targetCommentId: commentId },
        { status: 'RESOLVED', actionTaken: 'COMMENT_DELETED', reviewedAt: new Date() },
      ),
    ]);

    return { message: 'Comment deleted successfully' };
  }

  async getUmmahPosts(status?: string) {
    const query: any = {};
    if (status && status !== 'ALL') {
      query.status = status;
    } else {
      query.status = { $ne: 'DELETED' };
    }

    const posts = await UmmahPost.find(query)
      .populate('userId', 'email role')
      .sort({ createdAt: -1 })
      .limit(100)
      .lean();

    const userIds = Array.from(
      new Set(
        posts
          .map((p: any) => p.userId?._id?.toString())
          .filter(Boolean)
      )
    );
    const profiles =
      userIds.length > 0
        ? await Profile.find({ userId: { $in: userIds } })
            .select('userId fullName')
            .lean()
        : [];
    const nameMap = new Map(profiles.map((p) => [p.userId.toString(), p.fullName]));

    return posts.map((p: any) => {
      const uid = p.userId?._id?.toString();
      return {
        ...p,
        userId: p.userId
          ? {
              ...p.userId,
              fullName: uid ? nameMap.get(uid) : undefined,
            }
          : p.userId,
      };
    });
  }

  async createUmmahResource(data: {
    title: string;
    category: string;
    readTime?: string;
    content: string;
    author?: string;
    isPublished?: boolean;
  }) {
    const baseSlug = (data.title || 'guide')
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/(^-|-$)/g, '')
      .slice(0, 60);
    const slug = `${baseSlug || 'guide'}-${Date.now().toString(36)}`;

    return UmmahResource.create({
      title: data.title,
      slug,
      category: data.category || 'Halal Marriage',
      readTime: data.readTime || '5 min read',
      content: data.content,
      author: data.author || 'HalalSwipe Editorial',
      isPublished: data.isPublished !== false,
    });
  }

  async deleteUmmahResource(resourceId: string) {
    const deleted = await UmmahResource.findByIdAndDelete(resourceId);
    if (!deleted) {
      throw new NotFoundError('Resource guide not found');
    }
    return { message: 'Resource guide deleted successfully' };
  }

  async deleteUser(adminId: string, targetUserId: string) {
    if (adminId === targetUserId) {
      throw new ForbiddenError('You cannot delete your own admin account');
    }

    const targetUser = await User.findById(targetUserId);
    if (!targetUser) {
      throw new NotFoundError('User not found');
    }

    if (targetUser.role === 'ADMIN') {
      throw new ForbiddenError('Cannot delete another administrator account');
    }

    const userIdObj = new mongoose.Types.ObjectId(targetUserId);

    // Delete user and associated profile, swipes, matches, messages, reports, blocks
    await Promise.all([
      User.findByIdAndDelete(targetUserId),
      Profile.deleteMany({ userId: userIdObj }),
      Swipe.deleteMany({ $or: [{ swiperId: userIdObj }, { swipedId: userIdObj }] }),
      Match.deleteMany({ $or: [{ user1Id: userIdObj }, { user2Id: userIdObj }] }),
      Message.deleteMany({ $or: [{ senderId: userIdObj }, { receiverId: userIdObj }] }),
      UserBlock.deleteMany({ $or: [{ blockerId: userIdObj }, { blockedId: userIdObj }] }),
      BarakahMeeting.deleteMany({ $or: [{ hostUserId: userIdObj }, { participantUserId: userIdObj }] }),
      RoadmapProgress.deleteMany({ $or: [{ user1Id: userIdObj }, { user2Id: userIdObj }] }),
      AzuraSession.deleteMany({ userId: userIdObj }),
      AzuraSettings.deleteMany({ userId: userIdObj }),
      AzuraUsage.deleteMany({ userId: userIdObj }),
      SafetyReport.deleteMany({ $or: [{ reporterId: userIdObj }, { reportedId: userIdObj }] }),
    ]);

    return { message: 'User account and all related data deleted successfully' };
  }
}

export const adminService = new AdminService();
