export * from './user.types';
export * from './report.types';
export * from './ummah.types';

export interface DashboardStats {
  totalUsers: number;
  maleUsers: number;
  femaleUsers: number;
  activeMatches: number;
  pendingVerifications: number;
  pendingReports: number;
  todaySignups: number;
}
