import { apiClient } from '../api/client';
import { User, Profile, UserFilterParams } from '../types';

export const userService = {
  async getUsers(params?: UserFilterParams): Promise<{ users: (User & { profile?: Profile })[]; total: number }> {
    try {
      const res = await apiClient.get('/admin/users', { params });
      return res.data?.data || res.data || { users: [], total: 0 };
    } catch {
      // Fallback empty
      return { users: [], total: 0 };
    }
  },

  async getUserById(id: string): Promise<User & { profile?: Profile }> {
    const res = await apiClient.get(`/admin/users/${id}`);
    return res.data?.data || res.data;
  },

  async getPendingVerifications(status?: string): Promise<any[]> {
    try {
      const res = await apiClient.get('/admin/verifications', {
        params: status ? { status } : undefined,
      });
      return res.data?.data || res.data || [];
    } catch {
      return [];
    }
  },

  async reviewVerification(
    userId: string,
    decision: 'APPROVED' | 'REJECTED',
    rejectionReason?: string
  ): Promise<any> {
    const res = await apiClient.patch(`/admin/verifications/${userId}/decision`, {
      decision,
      rejectionReason,
    });
    return res.data?.data || res.data;
  },

  async verifySelfie(userId: string, isVerified: boolean): Promise<any> {
    const res = await apiClient.patch(`/admin/verifications/${userId}/decision`, {
      decision: isVerified ? 'APPROVED' : 'REJECTED',
    });
    return res.data?.data || res.data;
  },

  async updateUserRole(userId: string, role: string): Promise<any> {
    const res = await apiClient.patch(`/admin/users/${userId}/role`, { role });
    return res.data?.data || res.data;
  },

  async toggleUserBlock(userId: string, isBlocked: boolean): Promise<any> {
    const res = await apiClient.patch(`/admin/users/${userId}/status`, { isBlocked });
    return res.data?.data || res.data;
  },

  async deleteUser(userId: string): Promise<any> {
    const res = await apiClient.delete(`/admin/users/${userId}`);
    return res.data?.data || res.data;
  },

  async getReports(status?: string): Promise<any[]> {
    try {
      const res = await apiClient.get('/admin/reports', {
        params: status ? { status } : undefined,
      });
      return res.data?.data || res.data || [];
    } catch {
      return [];
    }
  },

  async resolveReport(reportId: string, status = 'RESOLVED'): Promise<any> {
    const res = await apiClient.patch(`/admin/reports/${reportId}`, { status });
    return res.data?.data || res.data;
  },

  async deletePost(postId: string): Promise<any> {
    const res = await apiClient.delete(`/admin/posts/${postId}`);
    return res.data?.data || res.data;
  },

  async deleteComment(commentId: string): Promise<any> {
    const res = await apiClient.delete(`/admin/comments/${commentId}`);
    return res.data?.data || res.data;
  },
};
