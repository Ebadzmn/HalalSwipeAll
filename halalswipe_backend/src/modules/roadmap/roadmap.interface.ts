import { RoadmapStage } from '../../database/models';

export interface StageCheckpoint {
  id: string;
  title: string;
  description: string;
  category: 'RELIGION' | 'FINANCE' | 'FAMILY' | 'LIFESTYLE' | 'EXPECTATIONS';
  completed: boolean;
}

export type Stage4TopicKey =
  | 'deen'
  | 'children'
  | 'finances'
  | 'family'
  | 'livingArrangements'
  | 'career'
  | 'conflict'
  | 'expectations';

export interface TopicProgressDetail {
  topicKey: string;
  status: 'PENDING' | 'DISCUSSING' | 'AGREED';
  user1Agreed: boolean;
  user2Agreed: boolean;
  isMyAgreed: boolean;
  isPartnerAgreed: boolean;
  notes?: string;
  lastDiscussedAt?: Date;
}

export interface StageHistoryItem {
  stage: RoadmapStage;
  stageNumber: number;
  title: string;
  startedAt: Date;
  completedAt?: Date;
  daysSpent: number;
  isCompleted: boolean;
}

export interface RoadmapDetails {
  matchId: string;
  roadmapStatus?: string;
  roadmapInitiatedBy?: string | null;
  currentStage: RoadmapStage;
  currentStageNumber: number;
  status: 'active' | 'paused' | 'ended' | 'completed';
  daysInCurrentStage: number;
  totalDaysInJourney: number;
  isMyStageApproved: boolean;
  isPartnerStageApproved: boolean;
  partnerApprovalStatus: 'NEITHER_APPROVED' | 'WAITING_FOR_PARTNER' | 'PARTNER_APPROVED' | 'MUTUALLY_CONFIRMED';
  completedTopics: string[];
  completedNikahTasks?: string[];
  totalTopics: number;
  topicDetails: TopicProgressDetail[];
  stageHistory: StageHistoryItem[];
  stages: {
    stage: RoadmapStage;
    stageNumber: number;
    title: string;
    description: string;
    isCompleted: boolean;
    isUnlocked: boolean;
    user1Approved: boolean;
    user2Approved: boolean;
    waliApproved: boolean;
    startedAt?: Date;
    completedAt?: Date;
  }[];
  myPrivateReflection?: {
    nikahTimeline?: string;
    intentAnswer?: string;
    isReadyForFamily?: boolean;
    istikharaStatus?: string;
    notes?: string;
  };
  partnerPrivateStatus?: {
    hasSubmittedIntent: boolean;
    hasSubmittedCheckpoint: boolean;
  };
  meetings: Array<{
    id: string;
    channelName: string;
    scheduledAt: Date;
    durationMin: number;
    waliName?: string;
    waliRelationship?: string;
    isInvitationAccepted: boolean;
    isCompleted: boolean;
  }>;
}


