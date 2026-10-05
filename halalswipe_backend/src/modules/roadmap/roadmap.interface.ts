import { RoadmapStage } from '../../database/models';

export interface StageCheckpoint {
  id: string;
  title: string;
  description: string;
  category: 'RELIGION' | 'FINANCE' | 'FAMILY' | 'LIFESTYLE' | 'EXPECTATIONS';
  completed: boolean;
}

export interface RoadmapDetails {
  matchId: string;
  currentStage: RoadmapStage;
  stages: {
    stage: RoadmapStage;
    title: string;
    isCompleted: boolean;
    isUnlocked: boolean;
    waliInvolved: boolean;
  }[];
}
