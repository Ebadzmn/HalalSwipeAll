export const APP_CONFIG = {
  appName: 'HalalSwipe Admin',
  appDescription: 'Management & Moderation Portal for HalalSwipe',
  apiUrl: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:5000/api/v1',
  storageKeys: {
    token: 'halalswipe_admin_token',
    user: 'halalswipe_admin_user',
  },
};
