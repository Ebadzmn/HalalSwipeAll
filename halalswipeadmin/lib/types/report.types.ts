import { User } from './user.types';

export type ReportStatus = 'PENDING' | 'RESOLVED' | 'DISMISSED';

export interface SafetyReport {
  _id: string;
  reporterId: User | string;
  reportedId: User | string;
  reason: string;
  description?: string;
  status: ReportStatus;
  createdAt: string;
  updatedAt: string;
}
