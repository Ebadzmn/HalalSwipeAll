import { apiClient } from '../api/client';
import { DashboardStats } from '../types';

export const statService = {
  async getDashboardStats(): Promise<DashboardStats> {
    try {
      const res = await apiClient.get('/admin/stats');
      return res.data?.data || res.data;
    } catch {
      // Mock / fallback values during development if backend admin route is pending
      return {
        totalUsers: 142,
        maleUsers: 84,
        femaleUsers: 58,
        activeMatches: 36,
        pendingVerifications: 8,
        pendingReports: 3,
        todaySignups: 12,
      };
    }
  },
};
