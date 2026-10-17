import { apiClient } from '../api/client';
import { SafetyReport, ReportStatus } from '../types';

export const reportService = {
  async getReports(status?: ReportStatus): Promise<SafetyReport[]> {
    try {
      const res = await apiClient.get('/admin/reports', { params: { status } });
      return res.data?.data || res.data || [];
    } catch {
      return [];
    }
  },

  async updateReportStatus(reportId: string, status: ReportStatus, resolutionNote?: string): Promise<any> {
    const res = await apiClient.patch(`/admin/reports/${reportId}`, { status, resolutionNote });
    return res.data?.data || res.data;
  },
};
