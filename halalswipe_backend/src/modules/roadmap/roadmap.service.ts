import mongoose from 'mongoose';
import { isMeetingOver } from './barakah-room.service';
import { Match, Profile, RoadmapProgress, BarakahMeeting, RoadmapStage, ITopicDetail } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { ForbiddenError } from '../../common/errors/forbidden.error';
import { ErrorCodes } from '../../common/constants/error-codes';
import { RoadmapDetails, Stage4TopicKey, TopicProgressDetail, StageHistoryItem } from './roadmap.interface';
import { getIO } from '../../sockets/socket.server';
import { resolveDisplayPhotos } from '../../common/utils/profile-fields';
import { CompatibilityJourneyService } from './compatibility-journey.service';

const journeyService = new CompatibilityJourneyService();

const STAGE_ORDER: RoadmapStage[] = [
  'STAGE_1_INTRO',
  'STAGE_2_VALUES',
  'STAGE_3_LIFESTYLE',
  'STAGE_4_DEEP_TOPICS',
  'STAGE_5_WALI_INVOLVEMENT',
  'STAGE_6_FAMILY_MEETING',
  'STAGE_7_FINAL_COMMITMENT',
];

const ALL_8_TOPICS: Stage4TopicKey[] = [
  'deen',
  'children',
  'finances',
  'family',
  'livingArrangements',
  'career',
  'conflict',
  'expectations',
];

const STAGE_NAME_MAP: Record<string, RoadmapStage> = {
  '1': 'STAGE_1_INTRO',
  'match': 'STAGE_1_INTRO',
  'STAGE_1_INTRO': 'STAGE_1_INTRO',
  '2': 'STAGE_2_VALUES',
  'understand': 'STAGE_2_VALUES',
  'STAGE_2_VALUES': 'STAGE_2_VALUES',
  '3': 'STAGE_3_LIFESTYLE',
  'confirmIntent': 'STAGE_3_LIFESTYLE',
  'STAGE_3_LIFESTYLE': 'STAGE_3_LIFESTYLE',
  '4': 'STAGE_4_DEEP_TOPICS',
  'talkSeriously': 'STAGE_4_DEEP_TOPICS',
  'STAGE_4_DEEP_TOPICS': 'STAGE_4_DEEP_TOPICS',
  '5': 'STAGE_5_WALI_INVOLVEMENT',
  'marriageCheckpoint': 'STAGE_5_WALI_INVOLVEMENT',
  'STAGE_5_WALI_INVOLVEMENT': 'STAGE_5_WALI_INVOLVEMENT',
  '6': 'STAGE_6_FAMILY_MEETING',
  'involveFamily': 'STAGE_6_FAMILY_MEETING',
  'STAGE_6_FAMILY_MEETING': 'STAGE_6_FAMILY_MEETING',
  '7': 'STAGE_7_FINAL_COMMITMENT',
  'moveTowardNikah': 'STAGE_7_FINAL_COMMITMENT',
  'STAGE_7_FINAL_COMMITMENT': 'STAGE_7_FINAL_COMMITMENT',
};

export class RoadmapService {
  private async getAuthorizedMatch(userId: string, matchId: string) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found or unauthorized');
    }

    const profiles = await Profile.find({ userId: { $in: [match.user1Id, match.user2Id] } })
      .select('userId gender')
      .lean();
    if (profiles.length < 2 || profiles[0].gender === profiles[1].gender) {
      throw new ForbiddenError('Same-gender roadmap journeys are not permitted');
    }

    return match;
  }

  async getRoadmapProgress(userId: string, matchId: string): Promise<RoadmapDetails> {
    const match = await this.getAuthorizedMatch(userId, matchId);

    const [progressList, meetings] = await Promise.all([
      RoadmapProgress.find({ matchId }),
      BarakahMeeting.find({ matchId }).sort({ scheduledAt: -1 }),
    ]);

    const currentStageIndex = Math.max(0, STAGE_ORDER.indexOf(match.currentStage));
    const isUser1 = match.user1Id.toString() === userId;
    const partnerId = isUser1 ? match.user2Id.toString() : match.user1Id.toString();

    const now = new Date();
    const matchStart = match.roadmapStartedAt || match.createdAt || now;
    const totalDaysInJourney = Math.max(1, Math.ceil((now.getTime() - new Date(matchStart).getTime()) / (1000 * 60 * 60 * 24)));

    const currentStageProgress = progressList.find((p) => p.stage === match.currentStage);
    const stageStart = currentStageProgress?.stageStartedAt || match.currentStageStartedAt || currentStageProgress?.createdAt || now;
    const daysInCurrentStage = Math.max(1, Math.ceil((now.getTime() - new Date(stageStart).getTime()) / (1000 * 60 * 60 * 24)));

    const isMyStageApproved = isUser1 ? Boolean(currentStageProgress?.isUser1Approved) : Boolean(currentStageProgress?.isUser2Approved);
    const isPartnerStageApproved = isUser1 ? Boolean(currentStageProgress?.isUser2Approved) : Boolean(currentStageProgress?.isUser1Approved);

    let partnerApprovalStatus: 'NEITHER_APPROVED' | 'WAITING_FOR_PARTNER' | 'PARTNER_APPROVED' | 'MUTUALLY_CONFIRMED' = 'NEITHER_APPROVED';
    if (isMyStageApproved && isPartnerStageApproved) {
      partnerApprovalStatus = 'MUTUALLY_CONFIRMED';
    } else if (isMyStageApproved && !isPartnerStageApproved) {
      partnerApprovalStatus = 'WAITING_FOR_PARTNER';
    } else if (!isMyStageApproved && isPartnerStageApproved) {
      partnerApprovalStatus = 'PARTNER_APPROVED';
    }

    // Collect 8 topics status with dual-confirmation
    const stage4Progress = progressList.find((p) => p.stage === 'STAGE_4_DEEP_TOPICS');
    const legacyCompletedTopics = stage4Progress?.completedTopics || [];

    const topicDetails: TopicProgressDetail[] = ALL_8_TOPICS.map((topicKey) => {
      const existingDetail = stage4Progress?.topicDetails?.find((td) => td.topicKey === topicKey);
      const isLegacy = legacyCompletedTopics.includes(topicKey);

      const u1Agreed = existingDetail ? existingDetail.user1Agreed : isLegacy;
      const u2Agreed = existingDetail ? existingDetail.user2Agreed : isLegacy;
      const isMyAgreed = isUser1 ? u1Agreed : u2Agreed;
      const isPartnerAgreed = isUser1 ? u2Agreed : u1Agreed;

      let status: 'PENDING' | 'DISCUSSING' | 'AGREED' = 'PENDING';
      if (u1Agreed && u2Agreed) {
        status = 'AGREED';
      } else if (u1Agreed || u2Agreed || existingDetail?.status === 'DISCUSSING') {
        status = 'DISCUSSING';
      }

      return {
        topicKey,
        status,
        user1Agreed: u1Agreed,
        user2Agreed: u2Agreed,
        isMyAgreed,
        isPartnerAgreed,
        notes: existingDetail?.notes,
        lastDiscussedAt: existingDetail?.lastDiscussedAt,
      };
    });

    const agreedTopics = topicDetails.filter((t) => t.status === 'AGREED').map((t) => t.topicKey);

    // Find current user's private reflection across progress records
    let myReflection: { nikahTimeline?: string; intentAnswer?: string; isReadyForFamily?: boolean; istikharaStatus?: string; notes?: string } | undefined;
    let partnerSubmittedIntent = false;
    let partnerSubmittedCheckpoint = false;

    for (const prog of progressList) {
      const myRef = prog.userReflections?.find((r) => r.userId?.toString() === userId);
      if (myRef) {
        myReflection = {
          nikahTimeline: myRef.timeline || myReflection?.nikahTimeline,
          intentAnswer: myRef.intentAnswer || myReflection?.intentAnswer,
          isReadyForFamily: myRef.isReadyForFamily !== undefined ? myRef.isReadyForFamily : myReflection?.isReadyForFamily,
          istikharaStatus: myRef.istikharaStatus || myReflection?.istikharaStatus,
          notes: myRef.notes || myReflection?.notes,
        };
      }

      const partnerRef = prog.userReflections?.find((r) => r.userId?.toString() === partnerId);
      if (partnerRef) {
        if (partnerRef.intentAnswer || partnerRef.timeline) partnerSubmittedIntent = true;
        if (partnerRef.isReadyForFamily !== undefined) partnerSubmittedCheckpoint = true;
      }
    }

    const stages = STAGE_ORDER.map((stage, idx) => {
      const progress = progressList.find((p) => p.stage === stage);
      return {
        stage,
        stageNumber: idx + 1,
        title: this.getStageTitle(stage),
        description: this.getStageDescription(stage),
        isUnlocked: idx <= currentStageIndex,
        isCompleted: Boolean(progress?.completedAt),
        user1Approved: Boolean(progress?.isUser1Approved),
        user2Approved: Boolean(progress?.isUser2Approved),
        waliApproved: Boolean(progress?.isWaliApproved),
        startedAt: progress?.stageStartedAt || progress?.createdAt,
        completedAt: progress?.completedAt,
      };
    });

    const stageHistory: StageHistoryItem[] = STAGE_ORDER.map((stage, idx) => {
      const prog = progressList.find((p) => p.stage === stage);
      const sStart = prog?.stageStartedAt || prog?.createdAt || match.createdAt;
      const sEnd = prog?.completedAt;
      const days = sEnd
        ? Math.max(1, Math.ceil((new Date(sEnd).getTime() - new Date(sStart).getTime()) / (1000 * 60 * 60 * 24)))
        : (idx === currentStageIndex ? daysInCurrentStage : 0);

      return {
        stage,
        stageNumber: idx + 1,
        title: this.getStageTitle(stage),
        startedAt: sStart,
        completedAt: sEnd,
        daysSpent: days,
        isCompleted: Boolean(sEnd),
      };
    });

    const isMatchCompleted = match.currentStage === 'STAGE_7_FINAL_COMMITMENT' && Boolean(progressList.find(p => p.stage === 'STAGE_7_FINAL_COMMITMENT')?.completedAt);

    return {
      matchId: match._id.toString(),
      roadmapStatus: match.roadmapStatus || 'NOT_STARTED',
      roadmapInitiatedBy: match.roadmapInitiatedBy?.toString() || null,
      currentStage: match.currentStage,
      currentStageNumber: currentStageIndex + 1,
      status: isMatchCompleted ? 'completed' : 'active',
      daysInCurrentStage,
      totalDaysInJourney,
      isMyStageApproved,
      isPartnerStageApproved,
      partnerApprovalStatus,
      completedTopics: agreedTopics.length > 0 ? agreedTopics : legacyCompletedTopics,
      completedNikahTasks:
        progressList.find((p) => p.stage === 'STAGE_7_FINAL_COMMITMENT')?.completedTopics || [],
      totalTopics: 8,
      topicDetails,
      stageHistory,
      stages,
      myPrivateReflection: myReflection,
      partnerPrivateStatus: {
        hasSubmittedIntent: partnerSubmittedIntent,
        hasSubmittedCheckpoint: partnerSubmittedCheckpoint,
      },
      meetings: meetings.map((m) => ({
        id: m._id.toString(),
        channelName: m.channelName,
        scheduledAt: m.scheduledAt,
        durationMin: m.durationMin,
        waliName: m.waliName,
        waliRelationship: m.waliRelationship,
        isInvitationAccepted: m.isInvitationAccepted,
        waliInvited: Boolean(m.waliEmail),
        agendaNote: m.agendaNote,
        isCompleted: m.isCompleted || isMeetingOver(m),
        isCancelled: Boolean(m.cancelledAt),
      })),
    };
  }

  async requestRoadmapStart(userId: string, matchId: string) {
    const match = await this.getAuthorizedMatch(userId, matchId);
    const isUser1 = match.user1Id.toString() === userId;
    const partnerId = isUser1 ? match.user2Id.toString() : match.user1Id.toString();

    if (match.roadmapStatus === 'ACTIVE') {
      return {
        matchId: match._id.toString(),
        roadmapStatus: 'ACTIVE',
        roadmapInitiatedBy: match.roadmapInitiatedBy?.toString() || userId,
        currentStage: match.currentStage,
      };
    }

    // If partner already initiated and this user also requests start, mutually activate!
    if (
      match.roadmapStatus === 'PENDING_ACCEPTANCE' &&
      match.roadmapInitiatedBy &&
      match.roadmapInitiatedBy.toString() !== userId
    ) {
      return this.respondRoadmapStart(userId, matchId, 'ACCEPT');
    }

    match.roadmapStatus = 'PENDING_ACCEPTANCE';
    match.roadmapInitiatedBy = new mongoose.Types.ObjectId(userId);
    match.roadmapRequestedAt = new Date();
    await match.save();

    try {
      const initiatorProfile = await Profile.findOne({ userId })
        .select('fullName photos liveSelfieImage')
        .lean();
      const photos = resolveDisplayPhotos(
        initiatorProfile?.photos,
        initiatorProfile?.liveSelfieImage,
      );
      const io = getIO();
      io.to(`user:${partnerId}`).emit('roadmap_start_requested', {
        matchId: match._id.toString(),
        initiatorId: userId,
        initiatorName: initiatorProfile?.fullName || 'Your Match',
        initiatorPhoto: photos[0] || '',
      });
    } catch {
      // Socket.io may not be initialized in isolated tests
    }

    return {
      matchId: match._id.toString(),
      roadmapStatus: 'PENDING_ACCEPTANCE',
      roadmapInitiatedBy: userId,
      currentStage: match.currentStage,
    };
  }

  async respondRoadmapStart(
    userId: string,
    matchId: string,
    action: 'ACCEPT' | 'DECLINE',
  ) {
    const match = await this.getAuthorizedMatch(userId, matchId);

    if (match.roadmapStatus === 'ACTIVE') {
      return {
        matchId: match._id.toString(),
        roadmapStatus: 'ACTIVE',
        currentStage: match.currentStage,
      };
    }

    if (
      match.roadmapInitiatedBy &&
      match.roadmapInitiatedBy.toString() === userId
    ) {
      throw new BadRequestError('Waiting for your partner to respond to your request');
    }

    const responderProfile = await Profile.findOne({ userId })
      .select('fullName photos liveSelfieImage')
      .lean();
    const responderPhotos = resolveDisplayPhotos(
      responderProfile?.photos,
      responderProfile?.liveSelfieImage,
    );
    const initiatorId = match.roadmapInitiatedBy?.toString();

    if (action === 'ACCEPT') {
      match.roadmapStatus = 'ACTIVE';
      match.roadmapStartedAt = new Date();
      match.currentStage = 'STAGE_1_INTRO';
      match.currentStageStartedAt = new Date();
      await match.save();

      try {
        const io = getIO();
        const payload = {
          matchId: match._id.toString(),
          roadmapStatus: 'ACTIVE',
          currentStage: match.currentStage,
          acceptedById: userId,
          acceptedByName: responderProfile?.fullName || 'Your Match',
          acceptedByPhoto: responderPhotos[0] || '',
        };
        io.to(`user:${match.user1Id.toString()}`).emit('roadmap_start_accepted', payload);
        io.to(`user:${match.user2Id.toString()}`).emit('roadmap_start_accepted', payload);
      } catch {
        // Socket.io may not be initialized in isolated tests
      }

      return {
        matchId: match._id.toString(),
        roadmapStatus: 'ACTIVE',
        currentStage: match.currentStage,
      };
    }

    match.roadmapStatus = 'DECLINED';
    match.roadmapInitiatedBy = undefined;
    await match.save();

    if (initiatorId) {
      try {
        const io = getIO();
        io.to(`user:${initiatorId}`).emit('roadmap_start_declined', {
          matchId: match._id.toString(),
          declinedById: userId,
          declinedByName: responderProfile?.fullName || 'Your Match',
        });
      } catch {}
    }

    return {
      matchId: match._id.toString(),
      roadmapStatus: 'DECLINED',
      currentStage: match.currentStage,
    };
  }

  async approveStage(userId: string, matchId: string, stageInput: string, notes?: string, timeline?: string) {
    const match = await this.getAuthorizedMatch(userId, matchId);

    const stageKey = STAGE_NAME_MAP[stageInput];
    if (!stageKey) {
      throw new BadRequestError(`Invalid roadmap stage: ${stageInput}`);
    }

    const currentIdx = STAGE_ORDER.indexOf(match.currentStage);
    const requestedIdx = STAGE_ORDER.indexOf(stageKey);

    if (requestedIdx > currentIdx) {
      throw new BadRequestError(
        `Cannot approve ${stageKey} while match is still on ${match.currentStage}`,
        ErrorCodes.ROADMAP_STAGE_LOCKED,
      );
    }

    if (requestedIdx < currentIdx) {
      const existingProgress = await RoadmapProgress.findOne({ matchId, stage: stageKey });
      return {
        progress: existingProgress,
        currentStage: match.currentStage,
        advancedToNextStage: false,
        alreadyCompleted: true,
      };
    }

    const isUser1 = match.user1Id.toString() === userId;
    const partnerId = isUser1 ? match.user2Id.toString() : match.user1Id.toString();

    let progress = await RoadmapProgress.findOne({ matchId, stage: stageKey });

    if (!progress) {
      progress = await RoadmapProgress.create({
        matchId,
        stage: stageKey,
        stageStartedAt: new Date(),
        isUser1Approved: isUser1,
        user1ApprovedAt: isUser1 ? new Date() : undefined,
        isUser2Approved: !isUser1,
        user2ApprovedAt: !isUser1 ? new Date() : undefined,
        timeline,
        notes,
      });
    } else {
      if (isUser1) {
        progress.isUser1Approved = true;
        progress.user1ApprovedAt = new Date();
      } else {
        progress.isUser2Approved = true;
        progress.user2ApprovedAt = new Date();
      }
      if (notes) progress.notes = notes;
      if (timeline) progress.timeline = timeline;
      await progress.save();
    }

    // Check if both candidates approved this stage
    let advancedToNextStage = false;
    if (progress.isUser1Approved && progress.isUser2Approved) {
      const stageIdx = STAGE_ORDER.indexOf(stageKey);
      const nextStage = STAGE_ORDER[stageIdx + 1];

      progress.completedAt = new Date();
      await progress.save();

      if (nextStage) {
        match.currentStage = nextStage;
        match.currentStageStartedAt = new Date();
        await match.save();
        advancedToNextStage = true;

        // Initialize progress for the new stage
        const existingNextProgress = await RoadmapProgress.findOne({ matchId, stage: nextStage });
        if (!existingNextProgress) {
          await RoadmapProgress.create({
            matchId,
            stage: nextStage,
            stageStartedAt: new Date(),
          });
        }
      }
    }

    // Realtime notification to partner via WebSocket
    try {
      const io = getIO();
      io.to(`user:${partnerId}`).emit('roadmap_stage_updated', {
        matchId,
        stage: stageKey,
        isPartnerApproved: true,
        advancedToNextStage,
        currentStage: match.currentStage,
      });
      io.to(`match:${matchId}`).emit('roadmap_stage_updated', {
        matchId,
        stage: stageKey,
        advancedToNextStage,
        currentStage: match.currentStage,
      });
    } catch (_) {}

    return {
      progress,
      currentStage: match.currentStage,
      advancedToNextStage,
      alreadyCompleted: false,
    };
  }

  async toggleTopic(userId: string, matchId: string, topic: Stage4TopicKey, statusInput?: 'PENDING' | 'DISCUSSING' | 'AGREED', notes?: string) {
    const match = await this.getAuthorizedMatch(userId, matchId);

    const isUser1 = match.user1Id.toString() === userId;
    const partnerId = isUser1 ? match.user2Id.toString() : match.user1Id.toString();

    let progress = await RoadmapProgress.findOne({ matchId, stage: 'STAGE_4_DEEP_TOPICS' });

    if (!progress) {
      progress = await RoadmapProgress.create({
        matchId,
        stage: 'STAGE_4_DEEP_TOPICS',
        stageStartedAt: new Date(),
        completedTopics: [],
        topicDetails: [],
      });
    }

    if (!progress.topicDetails) {
      progress.topicDetails = [];
    }

    let topicDetail = progress.topicDetails.find((t) => t.topicKey === topic);
    if (!topicDetail) {
      topicDetail = {
        topicKey: topic,
        status: statusInput || 'DISCUSSING',
        user1Agreed: isUser1,
        user2Agreed: !isUser1,
        user1AgreedAt: isUser1 ? new Date() : undefined,
        user2AgreedAt: !isUser1 ? new Date() : undefined,
        notes,
        lastDiscussedAt: new Date(),
      };
      progress.topicDetails.push(topicDetail);
    } else {
      if (isUser1) {
        topicDetail.user1Agreed = !topicDetail.user1Agreed;
        topicDetail.user1AgreedAt = topicDetail.user1Agreed ? new Date() : undefined;
      } else {
        topicDetail.user2Agreed = !topicDetail.user2Agreed;
        topicDetail.user2AgreedAt = topicDetail.user2Agreed ? new Date() : undefined;
      }

      if (topicDetail.user1Agreed && topicDetail.user2Agreed) {
        topicDetail.status = 'AGREED';
      } else if (topicDetail.user1Agreed || topicDetail.user2Agreed) {
        topicDetail.status = 'DISCUSSING';
      } else {
        topicDetail.status = 'PENDING';
      }

      if (notes) topicDetail.notes = notes;
      topicDetail.lastDiscussedAt = new Date();
    }

    // Sync legacy completedTopics array
    const agreedTopicKeys = progress.topicDetails
      .filter((t) => t.user1Agreed && t.user2Agreed)
      .map((t) => t.topicKey);
    progress.completedTopics = agreedTopicKeys;

    await progress.save();

    // Broadcast topic update
    try {
      const io = getIO();
      io.to(`user:${partnerId}`).emit('roadmap_topic_updated', {
        matchId,
        topic,
        topicDetails: progress.topicDetails,
        completedTopics: agreedTopicKeys,
      });
    } catch (_) {}

    return {
      matchId,
      completedTopics: progress.completedTopics,
      topicDetails: progress.topicDetails,
      isAllCompleted: agreedTopicKeys.length >= 8,
    };
  }

  async submitReflection(
    userId: string,
    matchId: string,
    data: {
      nikahTimeline?: string;
      intentAnswer?: string;
      isReadyForFamily?: boolean;
      istikharaStatus?: string;
      notes?: string;
    },
  ) {
    const match = await this.getAuthorizedMatch(userId, matchId);

    // Target current stage progress
    let progress = await RoadmapProgress.findOne({ matchId, stage: match.currentStage });
    if (!progress) {
      progress = await RoadmapProgress.create({
        matchId,
        stage: match.currentStage,
        stageStartedAt: new Date(),
      });
    }

    const userObjId = new mongoose.Types.ObjectId(userId);
    const existingRefIdx = progress.userReflections.findIndex((r) => r.userId?.toString() === userId);

    if (existingRefIdx >= 0) {
      progress.userReflections[existingRefIdx] = {
        userId: userObjId,
        intentAnswer: data.intentAnswer ?? progress.userReflections[existingRefIdx].intentAnswer,
        timeline: data.nikahTimeline ?? progress.userReflections[existingRefIdx].timeline,
        isReadyForFamily: data.isReadyForFamily !== undefined ? data.isReadyForFamily : progress.userReflections[existingRefIdx].isReadyForFamily,
        istikharaStatus: data.istikharaStatus ?? progress.userReflections[existingRefIdx].istikharaStatus,
        notes: data.notes ?? progress.userReflections[existingRefIdx].notes,
        updatedAt: new Date(),
      };
    } else {
      progress.userReflections.push({
        userId: userObjId,
        intentAnswer: data.intentAnswer,
        timeline: data.nikahTimeline,
        isReadyForFamily: data.isReadyForFamily,
        istikharaStatus: data.istikharaStatus,
        notes: data.notes,
        updatedAt: new Date(),
      });
    }

    await progress.save();

    return {
      success: true,
      message: 'Private reflection saved securely',
    };
  }

  /** Delegates to the guided-topic compatibility engine (see compatibility-journey.service.ts). */
  async recalculateCompatibility(userId: string, matchId: string) {
    return journeyService.recalculateForUser(userId, matchId);
  }

  async toggleNikahTask(userId: string, matchId: string, taskId: string) {
    if (!taskId || typeof taskId !== 'string') {
      throw new BadRequestError('taskId is required');
    }
    await this.getAuthorizedMatch(userId, matchId);

    let progress = await RoadmapProgress.findOne({
      matchId,
      stage: 'STAGE_7_FINAL_COMMITMENT',
    });

    if (!progress) {
      progress = await RoadmapProgress.create({
        matchId,
        stage: 'STAGE_7_FINAL_COMMITMENT',
        stageStartedAt: new Date(),
        completedTopics: [taskId],
      });
    } else {
      const current = new Set(progress.completedTopics || []);
      if (current.has(taskId)) {
        current.delete(taskId);
      } else {
        current.add(taskId);
      }
      progress.completedTopics = Array.from(current);
      await progress.save();
    }

    return {
      matchId,
      completedNikahTasks: progress.completedTopics || [],
    };
  }

  async pauseRoadmap(userId: string, matchId: string, reason?: string) {
    const match = await this.getAuthorizedMatch(userId, matchId);

    const isUser1 = match.user1Id.toString() === userId;
    const partnerId = isUser1 ? match.user2Id.toString() : match.user1Id.toString();

    let progress = await RoadmapProgress.findOne({ matchId, stage: match.currentStage });
    if (!progress) {
      progress = await RoadmapProgress.create({
        matchId,
        stage: match.currentStage,
        isPaused: true,
        pauseReason: reason || 'Mindful reflection pause',
      });
    } else {
      progress.isPaused = !progress.isPaused;
      if (reason) progress.pauseReason = reason;
      await progress.save();
    }

    // Broadcast pause status
    try {
      const io = getIO();
      io.to(`user:${partnerId}`).emit('roadmap_paused_updated', {
        matchId,
        isPaused: progress.isPaused,
        pauseReason: progress.pauseReason,
      });
    } catch (_) {}

    return {
      matchId,
      isPaused: progress.isPaused,
      pauseReason: progress.pauseReason,
    };
  }

  private getStageTitle(stage: RoadmapStage): string {
    switch (stage) {
      case 'STAGE_1_INTRO': return 'Stage 1: Match & Initial Compatibility';
      case 'STAGE_2_VALUES': return 'Stage 2: Understand Values & Deen Goals';
      case 'STAGE_3_LIFESTYLE': return 'Stage 3: Confirm Serious Nikah Intent';
      case 'STAGE_4_DEEP_TOPICS': return 'Stage 4: 8 Fundamental Premarital Pillars';
      case 'STAGE_5_WALI_INVOLVEMENT': return 'Stage 5: Marriage Checkpoint & Private Reflection';
      case 'STAGE_6_FAMILY_MEETING': return 'Stage 6: Involve Family & Barakah Room';
      case 'STAGE_7_FINAL_COMMITMENT': return 'Stage 7: Move Toward Nikah';
    }
  }

  private getStageDescription(stage: RoadmapStage): string {
    switch (stage) {
      case 'STAGE_1_INTRO': return 'Start the serious journey with useful context and compatibility alignment.';
      case 'STAGE_2_VALUES': return 'Explore major alignment strengths and areas worth discussing further in a calm, neutral space.';
      case 'STAGE_3_LIFESTYLE': return 'Confirm that both people are aligned and seriously exploring marriage timeline.';
      case 'STAGE_4_DEEP_TOPICS': return 'Explore the 8 fundamental premarital pillars at your own pace (Deen, Finances, Children, etc.).';
      case 'STAGE_5_WALI_INVOLVEMENT': return 'Calm reflection and compatibility re-check before family involvement.';
      case 'STAGE_6_FAMILY_MEETING': return 'Structured Wali and family introduction through the Barakah Room.';
      case 'STAGE_7_FINAL_COMMITMENT': return 'Complete in-app Roadmap and prepare for real-world legal and religious steps.';
    }
  }
}

