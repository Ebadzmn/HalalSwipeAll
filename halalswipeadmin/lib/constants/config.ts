// Global Base URL & Configuration Source of Truth
// Changing NEXT_PUBLIC_API_URL in .env.local (or the fallback here)
// automatically updates API requests, image URL resolution, and dashboard settings everywhere.

const RAW_API_URL = (
  process.env.NEXT_PUBLIC_API_URL || 'https://api.ebadzmn.live'
)
  .trim()
  .replace(/\/+$/, '');

// Normalize URLs: extract root baseUrl and ensure clean apiUrl with /api/v1 prefix
const cleanBaseUrl = RAW_API_URL.replace(/\/api(\/v\d+)?\/?$/i, '');
const cleanApiUrl = `${cleanBaseUrl}/api/v1`;

/**
 * Resolves static media/upload URLs against the global backend baseUrl.
 * Handles relative paths, legacy/dev machine IPs, and external CDN URLs.
 */
export const getImageUrl = (
  url?: string,
  fallback = 'https://images.unsplash.com/photo-1544717305-2782549b5136?w=600&h=400&fit=crop'
): string => {
  if (!url || typeof url !== 'string' || url.trim() === '') return fallback;

  const trimmed = url.trim();

  // If path is a local/remote uploads URL (e.g., http://10.10.7.39:5000/uploads/xyz or http://localhost:5000/uploads/xyz)
  if (trimmed.includes('/uploads/')) {
    const filename = trimmed.split('/uploads/').pop();
    if (filename) {
      return `${cleanBaseUrl}/uploads/${filename}`;
    }
  }

  // If it's a relative path
  if (trimmed.startsWith('/uploads/')) {
    return `${cleanBaseUrl}${trimmed}`;
  }

  return trimmed;
};

export const APP_CONFIG = {
  appName: process.env.NEXT_PUBLIC_APP_NAME || 'HalalSwipe Admin',
  appDescription: 'Management & Moderation Portal for HalalSwipe',
  baseUrl: cleanBaseUrl,
  apiUrl: cleanApiUrl,
  getImageUrl,
  storageKeys: {
    token: 'halalswipe_admin_token',
    user: 'halalswipe_admin_user',
  },
};
