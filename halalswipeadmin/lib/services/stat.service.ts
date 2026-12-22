import { apiClient } from '../api/client';
import { DashboardStats } from '../types';

export const statService = {
  async getDashboardStats(): Promise<DashboardStats> {
    const res = await apiClient.get('/admin/stats');
    return res.data?.data || res.data;
  },
};
