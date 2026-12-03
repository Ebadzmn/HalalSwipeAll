import { apiClient } from '../api/client';
import { UmmahPost, UmmahResource } from '../types';

export const ummahService = {
  async getPosts(status?: string): Promise<UmmahPost[]> {
    try {
      const res = await apiClient.get('/admin/ummah/posts', {
        params: status ? { status } : undefined,
      });
      const list = res.data?.data || res.data || [];
      return Array.isArray(list) ? list : [];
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
      const list = res.data?.data || res.data || [];
      return Array.isArray(list)
        ? list.map((r: any) => ({ ...r, _id: r._id || r.id }))
        : [];
    } catch {
      return [];
    }
  },

  async createResource(data: Partial<UmmahResource>): Promise<UmmahResource> {
    const res = await apiClient.post('/admin/ummah/resources', data);
    const created = res.data?.data || res.data;
    return { ...created, _id: created._id || created.id };
  },

  async deleteResource(id: string): Promise<any> {
    const res = await apiClient.delete(`/admin/ummah/resources/${id}`);
    return res.data?.data || res.data;
  },
};
