import { Profile, Swipe, Match, UserBlock, User, DailyMatch } from '../../database/models';
import { checkDealbreakers } from './matching.rules';
import { activityInfo } from '../../common/utils/activity.util';
import { evaluateIntentBadge } from '../../common/utils/intent-badge.util';
import { getConversationStarters } from './matching.insights';
import { MatchingAlgorithm } from './matching.algorithm';
import { NotFoundError } from '../../common/errors/not-found.error';
import { calculateAge, formatProfileLocation, resolveDisplayPhotos } from '../../common/utils/profile-fields';
import { getIO } from '../../sockets/socket.server';
import mongoose from 'mongoose';
import { hasMutualLike } from '../../common/utils/match-guard.util';
import { env } from '../../config/env.config';

export interface FeedFilters {
  page?: string | number;
  limit?: string | number;
  latitude?: string | number;
  longitude?: string | number;
  maxDistanceMiles?: string | number;
  city?: string;
  country?: string;
  includeRelocation?: string | boolean;
  ageMin?: string | number;
  ageMax?: string | number;
  educationLevel?: string;
  profession?: string;
  practicingLevel?: string;
}

export class MatchingService {
  async getFeed(userId: string, filters: FeedFilters = {}) {
    const page = Number(filters.page) || 1;
    const limit = Number(filters.limit) || 10;
    const skip = (page - 1) * limit;

    const userProfile = await Profile.findOne({ userId });
    if (!userProfile) {
      throw new NotFoundError('Profile not found');
    }

    const oppositeGender = userProfile.gender === 'MALE' ? 'FEMALE' : 'MALE';

    // Exclude admins, moderators, non-standard user roles
    const nonStandardUsers = await User.find({ role: { $in: ['ADMIN', 'MODERATOR', 'WALI'] } }).select('_id');
    const adminIds = nonStandardUsers.map((u) => u._id.toString());

    // Get list of users already swiped or blocked
    const [swiped, blocked] = await Promise.all([
      Swipe.find({ swiperId: userId }).select('swipedId'),
      UserBlock.find({
        $or: [{ blockerId: userId }, { blockedId: userId }],
      }).select('blockerId blockedId'),
    ]);

    const excludedIds = new Set<string>([
      userId,
      ...adminIds,
      ...swiped.map((s) => s.swipedId.toString()),
      ...blocked.map((b) => (b.blockerId.toString() === userId ? b.blockedId.toString() : b.blockerId.toString())),
    ]);

    // Build MongoDB query
    const query: any = {
      userId: { $nin: Array.from(excludedIds).map((id) => new mongoose.Types.ObjectId(id)) },
      gender: oppositeGender,
      showInDiscovery: { $ne: false },
      isIncognitoMode: { $ne: true },
      verificationStatus: 'APPROVED',
    };

    // City Filter (Flexible Substring / Case-Insensitive)
    if (filters.city && filters.city.trim().length > 0 && filters.city.toLowerCase() !== 'any') {
      const cleanCity = filters.city.trim();
      query.$or = [
        { city: { $regex: new RegExp(cleanCity, 'i') } },
        { location: { $regex: new RegExp(cleanCity, 'i') } },
      ];
    }

    // Country Filter
    if (filters.country && filters.country.trim().length > 0 && filters.country.toLowerCase() !== 'any') {
      query.country = { $regex: new RegExp(filters.country.trim(), 'i') };
    }

    // Practicing Level Filter
    if (filters.practicingLevel && filters.practicingLevel.toLowerCase() !== 'any') {
      query.practicingLevel = filters.practicingLevel;
    }

    // Education Level Filter
    if (filters.educationLevel && filters.educationLevel.toLowerCase() !== 'any') {
      query.educationLevel = { $regex: new RegExp(filters.educationLevel.trim(), 'i') };
    }

    // Profession Filter
    if (filters.profession && filters.profession.toLowerCase() !== 'any') {
      query.profession = { $regex: new RegExp(filters.profession.trim(), 'i') };
    }

    // Age Range Filter (Calculated via dateOfBirth)
    const ageMin = Number(filters.ageMin);
    const ageMax = Number(filters.ageMax);
    if (!isNaN(ageMin) || !isNaN(ageMax)) {
      const now = new Date();
      const dobQuery: any = {};
      if (!isNaN(ageMax) && ageMax > 0) {
        // Oldest birth date for max age
        const minDob = new Date(now.getFullYear() - ageMax - 1, now.getMonth(), now.getDate());
        dobQuery.$gte = minDob;
      }
      if (!isNaN(ageMin) && ageMin > 0) {
        // Youngest birth date for min age
        const maxDob = new Date(now.getFullYear() - ageMin, now.getMonth(), now.getDate());
        dobQuery.$lte = maxDob;
      }
      query.dateOfBirth = dobQuery;
    }

    // Fetch candidate profiles (oversample slightly to allow distance filtering)
    // Fetch a wide pool: dealbreakers, distance and scoring are applied before pagination,
    // so the best matches are never lost behind a DB page boundary.
    const POOL_SIZE = 300;
    const allCandidates = await Profile.find(query)
      .limit(POOL_SIZE)
      .populate('userId', 'isVerified role lastActiveAt')
      .lean();

    // HARD FILTER: mutual dealbreakers. A candidate who breaks either side's dealbreakers is never shown.
    // HARD FILTER: accounts inactive past INACTIVE_HIDE_DAYS are not shown until they return.
    const candidates = allCandidates.filter(
      (c) =>
        !checkDealbreakers(userProfile, c as any).blocked &&
        !activityInfo((c.userId as any)?.lastActiveAt).dormant,
    );

    // User's reference coordinates (from filter query or saved profile)
    const userLat = Number(filters.latitude) || userProfile.latitude || (userProfile.locationGeo?.coordinates?.[1]);
    const userLon = Number(filters.longitude) || userProfile.longitude || (userProfile.locationGeo?.coordinates?.[0]);
    const hasUserCoords = userLat !== undefined && userLon !== undefined && !isNaN(userLat) && !isNaN(userLon) && (userLat !== 0 || userLon !== 0);

    const maxDistMiles = Number(filters.maxDistanceMiles);
    const hasMaxDist = !isNaN(maxDistMiles) && maxDistMiles > 0 && maxDistMiles < 1000;
    const includeRelocation = String(filters.includeRelocation) !== 'false';

    // Find who already liked current user to prioritize them at top of feed
    const incomingLikes = await Swipe.find({
      swipedId: userId,
      action: { $in: ['LIKE', 'SUPERLIKE'] },
    }).select('swiperId');
    const likerUserIds = new Set(incomingLikes.map((s) => s.swiperId.toString()));

    // Process and score candidates
    let processedCandidates = candidates.map((candidate) => {
      const candLat = candidate.latitude || candidate.locationGeo?.coordinates?.[1];
      const candLon = candidate.longitude || candidate.locationGeo?.coordinates?.[0];
      const hasCandCoords = candLat !== undefined && candLon !== undefined && !isNaN(candLat) && !isNaN(candLon) && (candLat !== 0 || candLon !== 0);

      let distanceKm: number | undefined;
      let distanceMiles: number | undefined;
      let distanceText = '';

      const formattedLocation = formatProfileLocation(candidate);
      const locationParts = formattedLocation.split(',').map((s) => s.trim()).filter(Boolean);
      const cleanCity =
        candidate.city && candidate.city !== 'Not Set'
          ? candidate.city
          : locationParts[0] || '';
      const cleanCountry =
        candidate.country && candidate.country !== 'Not Set'
          ? candidate.country
          : locationParts.slice(1).join(', ') || '';

      if (hasUserCoords && hasCandCoords) {
        distanceKm = MatchingAlgorithm.calculateHaversineDistanceKm(userLat!, userLon!, candLat!, candLon!);
        distanceMiles = Math.round((distanceKm * 0.621371) * 10) / 10;

        if (distanceMiles < 1) {
          distanceText = 'Nearby (< 1 mile)';
        } else if (distanceMiles <= 5) {
          distanceText = `Within 5 miles`;
        } else {
          distanceText = `${Math.round(distanceMiles)} miles away`;
        }
      } else {
        // Fallback text if GPS coords are missing
        distanceText = formattedLocation || 'Location shared on match';
      }

      if (candidate.relocationWillingness === 'INTERNATIONAL') {
        distanceText = distanceText ? `${distanceText} • ✈️ Open to Relocate` : '✈️ Open to Relocate';
      }

      const isLiker = likerUserIds.has(candidate.userId?._id?.toString() || '');
      const { score: compatibilityScore, reasons: compatibilityReasons } = MatchingAlgorithm.explainCompatibility(
        userProfile,
        candidate as any,
        distanceKm,
      );

      const displayPhotos = resolveDisplayPhotos(candidate.photos, candidate.liveSelfieImage);

      const candLastActive = (candidate.userId as any)?.lastActiveAt as Date | undefined;
      const activity = activityInfo(candLastActive);
      const intentBadge = evaluateIntentBadge(candidate as any, candLastActive);
      // Private quiz data is never sent to other users
      const { readinessScore, readinessCategories, readinessTakenAt, intentStatement, ...publicCandidate } = candidate as any;

      return {
        ...publicCandidate,
        verifiedIntent: intentBadge.verified,
        readinessLevel: candidate.readinessLevel || null,
        activityLabel: candidate.showLastActive === false ? null : activity.label,
        isDemoted: activity.demoted,
        photos: displayPhotos,
        age: calculateAge(candidate.dateOfBirth),
        city: cleanCity,
        country: cleanCountry,
        location: formattedLocation || candidate.location,
        distanceKm,
        distanceMiles,
        distanceText,
        hasLikedYou: isLiker,
        compatibilityScore,
        compatibilityReasons,
      };
    });

    // Apply distance filter if requested
    if (hasMaxDist && hasUserCoords) {
      processedCandidates = processedCandidates.filter((c) => {
        if (c.distanceMiles !== undefined) {
          if (c.distanceMiles <= maxDistMiles) return true;
          // Keep candidates open to relocate internationally if setting enabled
          if (includeRelocation && c.relocationWillingness === 'INTERNATIONAL') return true;
          return false;
        }
        return true; // Keep if coordinates unknown so user doesn't get empty feed
      });
    }

    // Sort candidates: profiles who liked you first, then highest compatibility & nearest
    processedCandidates.sort((a, b) => {
      if (a.hasLikedYou && !b.hasLikedYou) return -1;
      if (!a.hasLikedYou && b.hasLikedYou) return 1;
      // Long-inactive profiles sink below active ones; verified intent gives a small boost
      if (a.isDemoted !== b.isDemoted) return a.isDemoted ? 1 : -1;
      const boost = (x: any) => x.compatibilityScore + (x.verifiedIntent ? 3 : 0);
      return boost(b) - boost(a);
    });

    const paginatedFeed = processedCandidates.slice(skip, skip + limit);

    return {
      feed: paginatedFeed,
      page,
      limit,
      totalReturned: paginatedFeed.length,
      totalEligible: processedCandidates.length,
      userLocation: hasUserCoords ? { latitude: userLat, longitude: userLon } : null,
    };
  }

  /** YYYY-MM-DD for the user's local day (tzOffsetMinutes = minutes east of UTC, e.g. Dhaka = 360). */
  private dateKey(tzOffsetMinutes = 0): string {
    const local = new Date(Date.now() + tzOffsetMinutes * 60 * 1000);
    return local.toISOString().slice(0, 10);
  }

  /**
   * Daily curated matches: 3-5 profiles per local day. Dealbreakers are enforced (via getFeed),
   * the list is frozen for the day, and profiles the user already acted on drop out of it.
   */
  async getDailyMatches(userId: string, tzOffsetMinutes = 0) {
    const DAILY_MAX = 5;
    const DAILY_MIN_SCORE = 50;
    const dateKey = this.dateKey(tzOffsetMinutes);

    const userProfile = await Profile.findOne({ userId });
    if (!userProfile) throw new NotFoundError('Profile not found');

    const pool = await this.getFeed(userId, { page: 1, limit: 300 });
    const byUserId = new Map<string, any>();
    for (const item of pool.feed as any[]) {
      const id = item.userId?._id?.toString() || item.userId?.toString();
      if (id) byUserId.set(id, item);
    }

    let doc = await DailyMatch.findOne({ userId, dateKey });
    if (!doc) {
      const ranked = [...byUserId.values()];
      const good = ranked.filter((c) => c.compatibilityScore >= DAILY_MIN_SCORE);
      const picks = (good.length >= 3 ? good : ranked).slice(0, DAILY_MAX);
      try {
        doc = await DailyMatch.create({
          userId,
          dateKey,
          profileUserIds: picks.map((p) => p.userId?._id || p.userId),
        });
      } catch {
        // concurrent request created it first
        doc = await DailyMatch.findOne({ userId, dateKey });
      }
    }

    // Keep the stored order; anything swiped/blocked/ineligible since morning is no longer in `byUserId`
    const items = (doc?.profileUserIds || [])
      .map((id) => byUserId.get(id.toString()))
      .filter(Boolean);

    const withStarters = await Promise.all(
      items.map(async (item: any) => ({
        ...item,
        conversationStarters: await getConversationStarters(userProfile as any, item, item.compatibilityReasons || []),
      })),
    );

    return {
      date: dateKey,
      total: withStarters.length,
      matches: withStarters,
      // next refresh at the user's next local midnight
      refreshesAt: new Date(
        Math.floor((Date.now() + tzOffsetMinutes * 60 * 1000) / 86400000 + 1) * 86400000 - tzOffsetMinutes * 60 * 1000,
      ).toISOString(),
    };
  }

  /** "Why this score" + conversation starters for one specific profile. */
  async getMatchInsights(userId: string, targetUserId: string) {
    if (!mongoose.Types.ObjectId.isValid(targetUserId)) throw new NotFoundError('Profile not found');
    const [userProfile, target] = await Promise.all([
      Profile.findOne({ userId }),
      Profile.findOne({ userId: targetUserId }).lean(),
    ]);
    if (!userProfile || !target) throw new NotFoundError('Profile not found');

    // A profile that breaks a dealbreaker is not available at all
    if (checkDealbreakers(userProfile, target as any).blocked) throw new NotFoundError('Profile not found');

    const { score, reasons } = MatchingAlgorithm.explainCompatibility(userProfile, target as any);
    const conversationStarters = await getConversationStarters(userProfile as any, target as any, reasons);
    return { compatibilityScore: score, compatibilityReasons: reasons, conversationStarters };
  }

  async getLikesReceived(userId: string) {
    const myProfile = await Profile.findOne({ userId }).lean();
    if (!myProfile) {
      return { total: 0, likes: [] };
    }
    const oppositeGender = myProfile.gender === 'MALE' ? 'FEMALE' : 'MALE';

    const incomingLikes = await Swipe.find({
      swipedId: userId,
      action: { $in: ['LIKE', 'SUPERLIKE'] },
    }).sort({ createdAt: -1 });

    // Exclude users already swiped back by current user and non-standard roles (ADMIN, etc.)
    const [mySwipes, nonStandardUsers] = await Promise.all([
      Swipe.find({ swiperId: userId }).select('swipedId'),
      User.find({ role: { $in: ['ADMIN', 'MODERATOR', 'WALI'] } }).select('_id'),
    ]);
    const mySwipedIds = new Set(mySwipes.map((s) => s.swipedId.toString()));
    const nonStandardIds = new Set(nonStandardUsers.map((u) => u._id.toString()));

    const pendingLikers: any[] = [];

    for (const like of incomingLikes) {
      const likerId = like.swiperId.toString();
      if (mySwipedIds.has(likerId) || nonStandardIds.has(likerId)) continue; // Already matched/passed or non-dating account

      const likerProfile = await Profile.findOne({ userId: like.swiperId });
      if (!likerProfile || likerProfile.gender !== oppositeGender) continue;
      if (checkDealbreakers(myProfile as any, likerProfile as any).blocked) continue; // dealbreaker: never shown

      const likerPhotos = resolveDisplayPhotos(likerProfile.photos, likerProfile.liveSelfieImage);

      pendingLikers.push({
        userId: likerId,
        name: likerProfile.fullName,
        age: calculateAge(likerProfile.dateOfBirth),
        avatarUrl: likerPhotos[0] || (likerProfile.gender === 'MALE'
          ? 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500'
          : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500'),
        city: likerProfile.city && likerProfile.city !== 'Not Set' ? likerProfile.city : formatProfileLocation(likerProfile),
        location: formatProfileLocation(likerProfile),
        gender: likerProfile.gender,
        profession: likerProfile.profession,
        likedAt: like.createdAt,
        isSuperLike: like.action === 'SUPERLIKE',
      });
    }

    return {
      total: pendingLikers.length,
      likes: pendingLikers,
    };
  }

  async handleSwipe(swiperId: string, swipedId: string, action: 'PASS' | 'LIKE' | 'SUPERLIKE') {
    if (swiperId === swipedId) {
      return {
        actionRecorded: false,
        isMatch: false,
        match: null,
      };
    }

    // Hardcoded Islamic opposite-gender enforcement on the server:
    // Male users can only swipe/match with Female users, and vice versa.
    const [p1, p2] = await Promise.all([
      Profile.findOne({ userId: swiperId }),
      Profile.findOne({ userId: swipedId }),
    ]);

    if (!p1 || !p2 || p1.gender === p2.gender) {
      return {
        actionRecorded: false,
        isMatch: false,
        match: null,
      };
    }

    // Record swipe
    await Swipe.findOneAndUpdate(
      { swiperId, swipedId },
      { swiperId, swipedId, action },
      { upsert: true, new: true },
    );

    // If swipe is LIKE/SUPERLIKE, check if other user already liked back
    let isMatch = false;
    let matchRecord = null;

    if (action === 'LIKE' || action === 'SUPERLIKE') {
      const mutualSwipe = await Swipe.findOne({
        swiperId: swipedId,
        swipedId: swiperId,
        action: { $in: ['LIKE', 'SUPERLIKE'] },
      });

      if (mutualSwipe) {
        isMatch = true;

        const score = MatchingAlgorithm.calculateCompatibility(p1, p2);

        const u1 = swiperId < swipedId ? swiperId : swipedId;
        const u2 = swiperId < swipedId ? swipedId : swiperId;

        matchRecord = await Match.findOneAndUpdate(
          { user1Id: u1, user2Id: u2 },
          {
            user1Id: u1,
            user2Id: u2,
            status: 'ACTIVE',
            compatibilityScore: score,
            currentStage: 'STAGE_1_INTRO',
          },
          { upsert: true, new: true },
        );

        // Notify the other user in real time so both phones see "It's a Match!"
        try {
          const io = getIO();
          const swiperPhotos = resolveDisplayPhotos(p1.photos, p1.liveSelfieImage);
          io.to(`user:${swipedId}`).emit('new_match', {
            matchId: matchRecord._id.toString(),
            compatibilityScore: score,
            partner: {
              _id: p1._id.toString(),
              userId: p1.userId.toString(),
              fullName: p1.fullName,
              gender: p1.gender,
              age: calculateAge(p1.dateOfBirth),
              city: p1.city,
              country: p1.country,
              location: formatProfileLocation(p1),
              profession: p1.profession,
              educationLevel: p1.educationLevel,
              photos: swiperPhotos,
              compatibilityScore: score,
            },
          });
        } catch {
          // Socket.io may not be initialized in isolated tests
        }
      }
    }

    return {
      actionRecorded: true,
      isMatch,
      match: matchRecord,
    };
  }

  async getMatchesAndConversations(userId: string) {
    const userObjectId = new mongoose.Types.ObjectId(userId);
    const myProfile = await Profile.findOne({ userId }).select('gender').lean();
    const expectedOppositeGender = myProfile ? (myProfile.gender === 'MALE' ? 'FEMALE' : 'MALE') : null;

    // Clean up any legacy corrupted self-matches if present
    await Match.deleteMany({
      $expr: { $eq: ['$user1Id', '$user2Id'] },
    }).catch(() => {});

    // Find all active matches for current user
    const matches = await Match.find({
      $or: [{ user1Id: userObjectId }, { user2Id: userObjectId }],
      status: 'ACTIVE',
    }).sort({ updatedAt: -1 });

    const newMatches: any[] = [];
    const conversations: any[] = [];

    for (const match of matches) {
      if (match.user1Id.toString() === match.user2Id.toString()) {
        continue;
      }

      const partnerId = match.user1Id.toString() === userId ? match.user2Id : match.user1Id;
      if (partnerId.toString() === userId) {
        continue;
      }
      if (!(await hasMutualLike(userId, partnerId.toString()))) continue;
      const partnerProfile = await Profile.findOne({ userId: partnerId });
      if (!partnerProfile) continue;
      if (expectedOppositeGender && partnerProfile.gender !== expectedOppositeGender) {
        continue;
      }

      // Find the most recent message in this match
      const lastMsg = await mongoose.model('Message').findOne({ matchId: match._id }).sort({ createdAt: -1 });
      const unreadCount = await mongoose.model('Message').countDocuments({
        matchId: match._id,
        receiverId: userObjectId,
        isRead: false,
      });

      const partnerUser = await User.findById(partnerId).select('lastActiveAt');
      const partnerActivity = activityInfo(partnerUser?.lastActiveAt);
      const partnerPhotos = resolveDisplayPhotos(partnerProfile.photos, partnerProfile.liveSelfieImage);
      const partnerData = {
        id: partnerId.toString(),
        name: partnerProfile.fullName,
        avatarUrl: partnerPhotos[0] || (partnerProfile.gender === 'MALE'
          ? 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500'
          : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500'),
        city: partnerProfile.city,
        gender: partnerProfile.gender,
        isOnline: !!partnerUser?.lastActiveAt && Date.now() - partnerUser.lastActiveAt.getTime() < 5 * 60 * 1000,
        activityLabel: partnerProfile.showLastActive === false ? null : activityInfo(partnerUser?.lastActiveAt).label,
        partnerInactiveDays: partnerActivity.days !== null && partnerActivity.days >= env.MATCH_STALL_DAYS ? Math.floor(partnerActivity.days) : null,
        verifiedIntent: evaluateIntentBadge(partnerProfile as any, partnerUser?.lastActiveAt).verified,
        profession: partnerProfile.profession,
      };

      if (!lastMsg) {
        // Unstarted chat => New match story bar
        newMatches.push({
          matchId: match._id.toString(),
          partner: partnerData,
          compatibilityScore: match.compatibilityScore || 85,
          currentStage: match.currentStage,
          matchedAt: match.createdAt,
        });

        // Also include in conversations list so it is immediately clickable in the message list
        conversations.push({
          matchId: match._id.toString(),
          partner: partnerData,
          lastMessage: {
            text: '✨ You matched! Tap to say As-salamu alaykum',
            senderId: '',
            timestamp: match.createdAt,
            isRead: true,
          },
          unreadCount: 0,
          currentStage: match.currentStage,
          compatibilityScore: match.compatibilityScore || 85,
          updatedAt: match.createdAt,
        });
      } else {
        // Active conversation
        conversations.push({
          matchId: match._id.toString(),
          partner: partnerData,
          lastMessage: {
            text: lastMsg.content,
            senderId: lastMsg.senderId.toString(),
            timestamp: lastMsg.createdAt,
            isRead: lastMsg.isRead,
          },
          unreadCount,
          currentStage: match.currentStage,
          compatibilityScore: match.compatibilityScore || 85,
          updatedAt: match.updatedAt,
        });
      }
    }

    return {
      newMatches,
      conversations,
    };
  }

  async unmatch(userId: string, matchId: string, reason?: string) {
    const match = await Match.findById(matchId);
    if (!match) {
      throw new NotFoundError('Match not found');
    }

    if (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId) {
      throw new NotFoundError('You are not a participant in this match');
    }

    match.status = 'UNMATCHED';
    await match.save();

    return { success: true, message: 'Match closed successfully' };
  }
}
