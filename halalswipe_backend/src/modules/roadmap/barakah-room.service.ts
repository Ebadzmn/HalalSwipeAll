import { Match, BarakahMeeting } from '../../database/models';
import { generateAgoraRtcToken } from '../../config/agora';
import { NotFoundError } from '../../common/errors/not-found.error';

export class BarakahRoomService {
  /**
   * Schedules a 3-party halal Barakah Room (Candidate 1 + Candidate 2 + Wali / Chaperone)
   */
  async scheduleMeeting(userId: string, matchId: string, scheduledAt: string, durationMin = 30) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found or unauthorized');
    }

    const channelName = `barakah_room_${matchId.slice(-6)}_${Date.now()}`;

    const meeting = await BarakahMeeting.create({
      matchId,
      channelName,
      scheduledAt: new Date(scheduledAt),
      durationMin,
    });

    return {
      meeting,
      joinDetails: {
        channelName,
        token: generateAgoraRtcToken(channelName, userId, 'publisher', durationMin * 60),
      },
    };
  }

  async getMeetingToken(userId: string, meetingId: string) {
    const meeting = await BarakahMeeting.findById(meetingId);

    if (!meeting) {
      throw new NotFoundError('Meeting session not found');
    }

    const token = generateAgoraRtcToken(meeting.channelName, userId, 'publisher', meeting.durationMin * 60);

    return {
      meetingId: meeting._id,
      channelName: meeting.channelName,
      token,
    };
  }
}
