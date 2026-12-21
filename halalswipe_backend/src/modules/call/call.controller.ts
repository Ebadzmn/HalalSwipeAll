import { Request, Response } from 'express';
import { generateAgoraRtcToken } from '../../config/agora';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { env } from '../../config/env.config';
import { ForbiddenError } from '../../common/errors/forbidden.error';

export class CallController {
  /**
   * Generate an Agora RTC token for 1-to-1 audio/video call
   * GET /api/v1/calls/token?channelName=...&role=publisher
   */
  async getCallToken(req: Request, res: Response) {
    const channelName = (req.query.channelName as string) || `halal_call_${Date.now()}`;
    if (channelName.trim().toLowerCase().startsWith('barakah_room_')) {
      throw new ForbiddenError('Barakah Room tokens must be obtained via /roadmap/barakah-room/token/:meetingId');
    }

    const role = (req.query.role as string) === 'subscriber' ? 'subscriber' : 'publisher';
    
    // Default expiration: 2 hours (7200 seconds)
    const expireTimeInSeconds = 7200;

    // Use 0 as uid so Agora allows the joining user dynamically or with mapped numeric id
    const token = generateAgoraRtcToken(channelName, 0, role, expireTimeInSeconds);

    return ResponseBuilder.success(
      res,
      {
        appId: env.AGORA_APP_ID,
        channelName,
        token,
        uid: 0,
        expireTimeInSeconds,
      },
      'Agora token generated successfully',
    );
  }
}
