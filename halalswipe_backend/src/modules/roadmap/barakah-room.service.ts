import { Match, Profile, BarakahMeeting } from '../../database/models';
import { generateAgoraRtcToken } from '../../config/agora';
import { NotFoundError } from '../../common/errors/not-found.error';
import { ForbiddenError } from '../../common/errors/forbidden.error';

export class BarakahRoomService {
  /**
   * Schedules a 3-party halal Barakah Room (Candidate 1 + Candidate 2 + Wali / Chaperone)
   */
  async scheduleMeeting(
    userId: string,
    matchId: string,
    scheduledAt: string,
    durationMin = 30,
    waliName?: string,
    waliRelationship?: string,
    agendaNote?: string,
  ) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found or unauthorized');
    }

    const profiles = await Profile.find({ userId: { $in: [match.user1Id, match.user2Id] } })
      .select('userId gender')
      .lean();
    if (profiles.length < 2 || profiles[0].gender === profiles[1].gender) {
      throw new ForbiddenError('Same-gender roadmap meetings are not permitted');
    }

    const channelName = `barakah_room_${matchId.toString().slice(-6)}_${Date.now()}`;

    const meeting = await BarakahMeeting.create({
      matchId,
      channelName,
      scheduledAt: new Date(scheduledAt),
      durationMin,
      waliName: waliName || 'Guardian',
      waliRelationship: waliRelationship || 'Father',
      isInvitationAccepted: true,
      agendaNote: agendaNote || 'Initial respectful family introduction and values conversation.',
      isCompleted: false,
    });

    const token = generateAgoraRtcToken(channelName, userId, 'publisher', durationMin * 60);

    return {
      meeting,
      joinDetails: {
        channelName,
        token,
        waliName: meeting.waliName,
        waliRelationship: meeting.waliRelationship,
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
      scheduledAt: meeting.scheduledAt,
      waliName: meeting.waliName,
      waliRelationship: meeting.waliRelationship,
      isCompleted: meeting.isCompleted,
    };
  }
}

