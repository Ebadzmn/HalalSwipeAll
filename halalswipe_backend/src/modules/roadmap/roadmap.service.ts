import { Match, RoadmapProgress, BarakahMeeting, RoadmapStage } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';

const STAGE_ORDER: RoadmapStage[] = [
  'STAGE_1_INTRO',
  'STAGE_2_VALUES',
  'STAGE_3_LIFESTYLE',
  'STAGE_4_DEEP_TOPICS',
  'STAGE_5_WALI_INVOLVEMENT',
  'STAGE_6_FAMILY_MEETING',
  'STAGE_7_FINAL_COMMITMENT',
];

export class RoadmapService {
  async getRoadmapProgress(userId: string, matchId: string) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found');
    }

    const [progressList, meetings] = await Promise.all([
      RoadmapProgress.find({ matchId }),
      BarakahMeeting.find({ matchId }),
    ]);

    const currentStageIndex = STAGE_ORDER.indexOf(match.currentStage);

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
      };
    });

    return {
      matchId: match._id,
      currentStage: match.currentStage,
      stages,
      meetings,
    };
  }

  async approveStage(userId: string, matchId: string, stage: RoadmapStage, notes?: string) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found');
    }

    const isUser1 = match.user1Id.toString() === userId;

    let progress = await RoadmapProgress.findOne({ matchId, stage });

    if (!progress) {
      progress = await RoadmapProgress.create({
        matchId,
        stage,
        isUser1Approved: isUser1,
        isUser2Approved: !isUser1,
        notes,
      });
    } else {
      if (isUser1) progress.isUser1Approved = true;
      else progress.isUser2Approved = true;
      if (notes) progress.notes = notes;
      await progress.save();
    }

    // Check if both approved
    if (progress.isUser1Approved && progress.isUser2Approved) {
      const stageIdx = STAGE_ORDER.indexOf(stage);
      const nextStage = STAGE_ORDER[stageIdx + 1];

      progress.completedAt = new Date();
      await progress.save();

      if (nextStage) {
        match.currentStage = nextStage;
        await match.save();
      }
    }

    return progress;
  }

  private getStageTitle(stage: RoadmapStage): string {
    switch (stage) {
      case 'STAGE_1_INTRO': return 'Stage 1: Introductory Adab & Icebreaking';
      case 'STAGE_2_VALUES': return 'Stage 2: Core Islamic Values & Deen Goals';
      case 'STAGE_3_LIFESTYLE': return 'Stage 3: Daily Routine, Finances & Hobbies';
      case 'STAGE_4_DEEP_TOPICS': return 'Stage 4: 100 Halal Nikah Questions & Dealbreakers';
      case 'STAGE_5_WALI_INVOLVEMENT': return 'Stage 5: Wali Introduction & Approval';
      case 'STAGE_6_FAMILY_MEETING': return 'Stage 6: Family & In-laws Alignment';
      case 'STAGE_7_FINAL_COMMITMENT': return 'Stage 7: Mahr Agreement & Nikah Date';
    }
  }

  private getStageDescription(stage: RoadmapStage): string {
    switch (stage) {
      case 'STAGE_4_DEEP_TOPICS': return 'Guided structured questions covering Mahr, living arrangements, in-laws, and career.';
      case 'STAGE_5_WALI_INVOLVEMENT': return 'Wali joins the conversation or Barakah Room meeting.';
      default: return 'Step towards completing the Sunnah of Nikah in a guided halal environment.';
    }
  }
}
