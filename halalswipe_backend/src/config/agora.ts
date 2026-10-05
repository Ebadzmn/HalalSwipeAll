import { RtcTokenBuilder, RtcRole } from 'agora-access-token';
import { env } from './env.config';

export const generateAgoraRtcToken = (
  channelName: string,
  uid: number | string,
  role: 'publisher' | 'subscriber' = 'publisher',
  expireTimeInSeconds = 3600,
): string => {
  const appId = env.AGORA_APP_ID || 'mock_agora_app_id';
  const appCertificate = env.AGORA_APP_CERTIFICATE || 'mock_agora_app_cert';

  const currentTimestamp = Math.floor(Date.now() / 1000);
  const privilegeExpiredTs = currentTimestamp + expireTimeInSeconds;

  const agoraRole = role === 'publisher' ? RtcRole.PUBLISHER : RtcRole.SUBSCRIBER;

  if (appId === 'mock_agora_app_id' || !appCertificate) {
    return `mock_rtc_token_for_${channelName}_${uid}_${Date.now()}`;
  }

  return RtcTokenBuilder.buildTokenWithUid(
    appId,
    appCertificate,
    channelName,
    typeof uid === 'string' ? 0 : uid,
    agoraRole,
    privilegeExpiredTs,
  );
};
