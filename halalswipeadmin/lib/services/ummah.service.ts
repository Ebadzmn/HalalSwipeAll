import { apiClient } from '../api/client';
import { UmmahPost, UmmahResource } from '../types';

export const ummahService = {
  async getPosts(status?: string): Promise<UmmahPost[]> {
    try {
      const res = await apiClient.get('/admin/ummah/posts', { params: { status } });
      return res.data?.data || res.data || [];
    } catch {
      return [];
    }
  },

  async deletePost(postId: string): Promise<any> {
    const res = await apiClient.delete(`/admin/ummah/posts/${postId}`);
    return res.data?.data || res.data;
  },

  async getResources(): Promise<UmmahResource[]> {
    try {
      const res = await apiClient.get('/ummah/resources');
      return res.data?.data || res.data || [];
    } catch {
      return [];
    }
  },

  async createResource(data: Partial<UmmahResource>): Promise<UmmahResource> {
    const res = await apiClient.post('/admin/ummah/resources', data);
    return res.data?.data || res.data;
  },

  async deleteResource(id: string): Promise<any> {
    const res = await apiClient.delete(`/admin/ummah/resources/${id}`);
    return res.data?.data || res.data;
  },
};
