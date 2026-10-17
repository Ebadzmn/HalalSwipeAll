import { apiClient } from '../api/client';
import { APP_CONFIG } from '../constants/config';
import { User } from '../types';

export interface LoginResponse {
  user: User;
  token: string;
}

export const authService = {
  async login(email: string, password: string): Promise<LoginResponse> {
    const res = await apiClient.post('/auth/login', { email, password });
    const data = res.data?.data || res.data;
    const token = data.tokens?.accessToken || data.token || data.accessToken;

    if (!token) {
      throw new Error('Authentication failed: No token received from server');
    }

    const user = data.user;
    if (user && user.role !== 'ADMIN' && user.role !== 'MODERATOR') {
      throw new Error('Access denied: You do not have administrator permissions.');
    }

    localStorage.setItem(APP_CONFIG.storageKeys.token, token);
    localStorage.setItem(APP_CONFIG.storageKeys.user, JSON.stringify(user));

    return { user, token };
  },

  logout() {
    localStorage.removeItem(APP_CONFIG.storageKeys.token);
    localStorage.removeItem(APP_CONFIG.storageKeys.user);
    window.location.href = '/login';
  },

  getCurrentUser(): User | null {
    if (typeof window === 'undefined') return null;
    const userStr = localStorage.getItem(APP_CONFIG.storageKeys.user);
    try {
      return userStr ? JSON.parse(userStr) : null;
    } catch {
      return null;
    }
  },

  isAuthenticated(): boolean {
    if (typeof window === 'undefined') return false;
    return !!localStorage.getItem(APP_CONFIG.storageKeys.token);
  },
};
