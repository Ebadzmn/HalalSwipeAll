import crypto from 'crypto';
import { Match, Profile, BarakahMeeting, User } from '../../database/models';
import { generateAgoraRtcToken } from '../../config/agora';
import { NotFoundError } from '../../common/errors/not-found.error';
import { ForbiddenError } from '../../common/errors/forbidden.error';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { UnauthorizedError } from '../../common/errors/unauthorized.error';
import { ErrorCodes } from '../../common/constants/error-codes';
import { JwtUtil } from '../../common/utils/jwt.util';
import { sendEmail, maskEmail } from '../../common/utils/email.util';
import { env } from '../../config/env.config';
import { getIO } from '../../sockets/socket.server';

export type BarakahTokenActor =
  | { kind: 'USER'; userId: string; email?: string; role?: string }
  | { kind: 'WALI_GUEST'; meetingId: string; waliEmail: string; waliName?: string };

const MAX_WALI_OTP_ATTEMPTS = 5;
const WALI_OTP_TTL_MS = 10 * 60 * 1000;

function hashSecret(value: string): string {
  return crypto.createHash('sha256').update(value).digest('hex');
}

function timingSafeHexEqual(a: string, b: string): boolean {
  const bufA = Buffer.from(a, 'hex');
  const bufB = Buffer.from(b, 'hex');
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
}

export class BarakahRoomService {
  /**
   * Schedules a 3-party halal Barakah Room (Candidate 1 + Candidate 2 + Invited Wali / Chaperone)
   */
  async scheduleMeeting(
    userId: string,
    matchId: string,
    scheduledAt: string,
    durationMin = 30,
    waliName?: string,
    waliRelationship?: string,
    agendaNote?: string,
    waliEmail?: string,
  ) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found or unauthorized');
    }
    if (match.status !== 'ACTIVE') {
      throw new ForbiddenError('Cannot schedule a Barakah Room for an inactive match');
    }

    const profiles = await Profile.find({ userId: { $in: [match.user1Id, match.user2Id] } })
      .select('userId gender fullName waliId waliEmail waliName waliRelationship')
      .lean();
    if (profiles.length < 2 || profiles[0].gender === profiles[1].gender) {
      throw new ForbiddenError('Same-gender roadmap meetings are not permitted');
    }

    const existingMeeting = await BarakahMeeting.findOne({
      matchId,
      isCompleted: false,
    }).lean();
    if (existingMeeting) {
      throw new BadRequestError(
        'A Barakah Room meeting is already scheduled for this match and cannot be changed.',
      );
    }

    const hostProfile = profiles.find((p) => p.userId.toString() === userId);
    const resolvedWaliEmail = (waliEmail || hostProfile?.waliEmail)?.trim().toLowerCase();
    const resolvedWaliName = waliName || hostProfile?.waliName || 'Guardian';
    const resolvedWaliRelationship = waliRelationship || hostProfile?.waliRelationship || 'Father';

    let resolvedWaliUserId = hostProfile?.waliId;
    if (!resolvedWaliUserId && resolvedWaliEmail) {
      const existingWali = await User.findOne({ email: resolvedWaliEmail }).select('_id').lean();
      if (existingWali) {
        resolvedWaliUserId = existingWali._id;
      }
    }

    const scheduledDate = new Date(scheduledAt);
    const channelName = `barakah_room_${matchId.toString().slice(-6)}_${Date.now()}`;

    let rawInviteToken: string | undefined;
    let waliInviteTokenHash: string | undefined;
    let waliInviteExpiresAt: Date | undefined;

    if (resolvedWaliEmail) {
      rawInviteToken = crypto.randomBytes(32).toString('hex');
      waliInviteTokenHash = hashSecret(rawInviteToken);
      const minExpiry = Date.now() + 7 * 24 * 60 * 60 * 1000;
      const meetingEndExpiry = scheduledDate.getTime() + (durationMin + 120) * 60 * 1000;
      waliInviteExpiresAt = new Date(Math.max(minExpiry, meetingEndExpiry));
    }

    const meeting = await BarakahMeeting.create({
      matchId,
      hostUserId: userId,
      channelName,
      scheduledAt: scheduledDate,
      durationMin,
      waliUserId: resolvedWaliUserId,
      waliName: resolvedWaliName,
      waliRelationship: resolvedWaliRelationship,
      waliEmail: resolvedWaliEmail,
      waliInviteTokenHash,
      waliInviteExpiresAt,
      isInvitationAccepted: false,
      agendaNote: agendaNote || 'Initial respectful family introduction and values conversation.',
      isCompleted: false,
    });

    if (resolvedWaliEmail && rawInviteToken) {
      await this.sendWaliInviteEmail({
        waliEmail: resolvedWaliEmail,
        waliName: resolvedWaliName,
        waliRelationship: resolvedWaliRelationship,
        hostName: hostProfile?.fullName || 'Your family member',
        scheduledAt: scheduledDate,
        durationMin,
        agendaNote: meeting.agendaNote || '',
        inviteToken: rawInviteToken,
      });
    }

    const token = generateAgoraRtcToken(channelName, userId, 'publisher', durationMin * 60);

    return {
      meeting,
      joinDetails: {
        channelName,
        token,
        waliName: meeting.waliName,
        waliRelationship: meeting.waliRelationship,
        waliInvited: Boolean(resolvedWaliEmail),
      },
    };
  }

  /**
   * Invites or updates the Wali for an existing Barakah Room meeting and sends a Magic Link email.
   */
  async inviteWali(
    userId: string,
    meetingId: string,
    waliEmail: string,
    waliName?: string,
    waliRelationship?: string,
  ) {
    const meeting = await BarakahMeeting.findById(meetingId);
    if (!meeting) {
      throw new NotFoundError('Meeting session not found');
    }
    if (meeting.isCompleted) {
      throw new ForbiddenError('Cannot invite a Wali to a completed meeting');
    }

    const match = await Match.findById(meeting.matchId);
    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new ForbiddenError('Only match participants can invite a Wali to this meeting');
    }
    if (match.status !== 'ACTIVE') {
      throw new ForbiddenError('Match is not active');
    }

    const normalizedEmail = waliEmail.trim().toLowerCase();
    const hostProfile = await Profile.findOne({ userId }).select('fullName').lean();
    const existingWali = await User.findOne({ email: normalizedEmail }).select('_id').lean();

    const rawInviteToken = crypto.randomBytes(32).toString('hex');
    const minExpiry = Date.now() + 7 * 24 * 60 * 60 * 1000;
    const meetingEndExpiry = meeting.scheduledAt.getTime() + (meeting.durationMin + 120) * 60 * 1000;

    meeting.waliEmail = normalizedEmail;
    meeting.waliName = waliName || meeting.waliName || 'Guardian';
    meeting.waliRelationship = waliRelationship || meeting.waliRelationship || 'Father';
    meeting.waliUserId = existingWali?._id;
    meeting.waliInviteTokenHash = hashSecret(rawInviteToken);
    meeting.waliInviteExpiresAt = new Date(Math.max(minExpiry, meetingEndExpiry));
    meeting.waliOtpHash = undefined;
    meeting.waliOtpExpiresAt = undefined;
    meeting.waliOtpAttempts = 0;
    meeting.isInvitationAccepted = false;

    await meeting.save();

    await this.sendWaliInviteEmail({
      waliEmail: normalizedEmail,
      waliName: meeting.waliName,
      waliRelationship: meeting.waliRelationship,
      hostName: hostProfile?.fullName || 'Your family member',
      scheduledAt: meeting.scheduledAt,
      durationMin: meeting.durationMin,
      agendaNote: meeting.agendaNote || '',
      inviteToken: rawInviteToken,
    });

    return {
      meetingId: meeting._id,
      waliName: meeting.waliName,
      waliRelationship: meeting.waliRelationship,
      maskedWaliEmail: maskEmail(normalizedEmail),
      inviteSent: true,
    };
  }

  /**
   * Step 1 (Guest Wali): Request a 6-digit OTP sent to the invited Wali's email using the Magic Link token.
   */
  async requestWaliOtp(inviteToken: string) {
    const meeting = await BarakahMeeting.findOne({
      waliInviteTokenHash: hashSecret(inviteToken),
    }).select('+waliInviteTokenHash');

    if (!meeting) {
      throw new UnauthorizedError('Invalid or unknown Barakah Room invitation link', ErrorCodes.INVALID_TOKEN);
    }
    if (meeting.isCompleted) {
      throw new ForbiddenError('This Barakah Room meeting has already ended');
    }
    if (!meeting.waliInviteExpiresAt || meeting.waliInviteExpiresAt.getTime() < Date.now()) {
      throw new UnauthorizedError('This invitation link has expired', ErrorCodes.TOKEN_EXPIRED);
    }
    if (!meeting.waliEmail) {
      throw new BadRequestError('No Wali email is associated with this invitation');
    }

    const otp = crypto.randomInt(100000, 1000000).toString();
    meeting.waliOtpHash = hashSecret(otp);
    meeting.waliOtpExpiresAt = new Date(Date.now() + WALI_OTP_TTL_MS);
    meeting.waliOtpAttempts = 0;
    await meeting.save();

    await sendEmail({
      to: meeting.waliEmail,
      subject: 'Your HalalSwipe Barakah Room Verification Code',
      text:
        `Assalamu Alaikum ${meeting.waliName || 'Guardian'},\n\n` +
        `Your 6-digit verification code to join the Barakah Room is: ${otp}\n\n` +
        `This code expires in 10 minutes. Do not share this code with anyone.\n\n` +
        `JazakAllahu Khayran,\nTeam HalalSwipe`,
      html:
        `<p>Assalamu Alaikum <strong>${meeting.waliName || 'Guardian'}</strong>,</p>` +
        `<p>Your 6-digit verification code to join the Barakah Room is:</p>` +
        `<h2 style="letter-spacing: 4px;">${otp}</h2>` +
        `<p>This code expires in 10 minutes. Do not share this code with anyone.</p>` +
        `<p>JazakAllahu Khayran,<br/>Team HalalSwipe</p>`,
    });

    return {
      maskedEmail: maskEmail(meeting.waliEmail),
      expiresInSeconds: WALI_OTP_TTL_MS / 1000,
      waliName: meeting.waliName,
    };
  }

  /**
   * Step 2 (Guest Wali): Verify OTP and issue a meeting-scoped Guest Wali JWT + Agora join token.
   */
  async verifyWaliOtp(inviteToken: string, otp: string) {
    const meeting = await BarakahMeeting.findOne({
      waliInviteTokenHash: hashSecret(inviteToken),
    }).select('+waliInviteTokenHash +waliOtpHash');

    if (!meeting) {
      throw new UnauthorizedError('Invalid or unknown Barakah Room invitation link', ErrorCodes.INVALID_TOKEN);
    }
    if (meeting.isCompleted) {
      throw new ForbiddenError('This Barakah Room meeting has already ended');
    }
    if (!meeting.waliInviteExpiresAt || meeting.waliInviteExpiresAt.getTime() < Date.now()) {
      throw new UnauthorizedError('This invitation link has expired', ErrorCodes.TOKEN_EXPIRED);
    }
    if (!meeting.waliOtpHash || !meeting.waliOtpExpiresAt || meeting.waliOtpExpiresAt.getTime() < Date.now()) {
      throw new UnauthorizedError('OTP has expired. Please request a new code.', ErrorCodes.OTP_EXPIRED);
    }
    if (meeting.waliOtpAttempts >= MAX_WALI_OTP_ATTEMPTS) {
      throw new ForbiddenError('Too many invalid OTP attempts. Please request a new code.');
    }

    const incomingOtpHash = hashSecret(otp);
    if (!timingSafeHexEqual(incomingOtpHash, meeting.waliOtpHash)) {
      meeting.waliOtpAttempts += 1;
      await meeting.save();
      throw new UnauthorizedError('Invalid verification code', ErrorCodes.INVALID_OTP);
    }

    const match = await Match.findById(meeting.matchId);
    if (!match || match.status !== 'ACTIVE') {
      throw new ForbiddenError('This match is no longer active');
    }

    meeting.waliOtpHash = undefined;
    meeting.waliOtpExpiresAt = undefined;
    meeting.waliOtpAttempts = 0;
    meeting.isInvitationAccepted = true;
    await meeting.save();

    const guestTokenTtlSeconds = Math.max(meeting.durationMin * 60 + 3600, 7200);
    const waliAccessToken = JwtUtil.generateWaliGuestToken(
      {
        meetingId: meeting._id.toString(),
        waliEmail: meeting.waliEmail!,
        waliName: meeting.waliName,
      },
      guestTokenTtlSeconds,
    );

    const token = generateAgoraRtcToken(meeting.channelName, 0, 'publisher', meeting.durationMin * 60);

    return {
      waliAccessToken,
      meetingId: meeting._id,
      channelName: meeting.channelName,
      token,
      scheduledAt: meeting.scheduledAt,
      durationMin: meeting.durationMin,
      waliName: meeting.waliName,
      waliRelationship: meeting.waliRelationship,
      isCompleted: meeting.isCompleted,
    };
  }

  /**
   * Generates an Agora RTC join token ONLY for the two Match participants or the Invited Wali.
   */
  async getMeetingToken(actor: BarakahTokenActor, meetingId: string) {
    const meeting = await BarakahMeeting.findById(meetingId);

    if (!meeting) {
      throw new NotFoundError('Meeting session not found');
    }
    if (meeting.isCompleted) {
      throw new ForbiddenError('This Barakah Room meeting has already ended');
    }

    const match = await Match.findById(meeting.matchId);
    if (!match || match.status !== 'ACTIVE') {
      throw new ForbiddenError('Match is not active');
    }

    let isAuthorized = false;

    if (actor.kind === 'WALI_GUEST') {
      isAuthorized =
        actor.meetingId === meeting._id.toString() &&
        meeting.isInvitationAccepted &&
        Boolean(meeting.waliEmail) &&
        meeting.waliEmail!.toLowerCase() === actor.waliEmail.toLowerCase();
    } else {
      const isMatchParticipant =
        match.user1Id.toString() === actor.userId || match.user2Id.toString() === actor.userId;
      const isInvitedWaliUser =
        Boolean(meeting.waliUserId && meeting.waliUserId.toString() === actor.userId) ||
        (actor.role === 'WALI' &&
          Boolean(meeting.waliEmail && actor.email && meeting.waliEmail.toLowerCase() === actor.email.toLowerCase()));

      isAuthorized = isMatchParticipant || isInvitedWaliUser;
    }

    if (!isAuthorized) {
      throw new ForbiddenError('Only match participants and the invited Wali can join this Barakah Room');
    }

    // Flutter AgoraCallService joins with numeric uid: 0, so token must also be generated for uid 0
    const token = generateAgoraRtcToken(meeting.channelName, 0, 'publisher', meeting.durationMin * 60);

    return {
      meetingId: meeting._id,
      channelName: meeting.channelName,
      token,
      scheduledAt: meeting.scheduledAt,
      durationMin: meeting.durationMin,
      waliName: meeting.waliName,
      waliRelationship: meeting.waliRelationship,
      isCompleted: meeting.isCompleted,
    };
  }

  private async sendWaliInviteEmail(params: {
    waliEmail: string;
    waliName: string;
    waliRelationship: string;
    hostName: string;
    scheduledAt: Date;
    durationMin: number;
    agendaNote: string;
    inviteToken: string;
  }) {
    const webJoinUrl = `${env.APP_WEB_URL.replace(/\/$/, '')}/barakah-room/join?token=${params.inviteToken}`;
    const deepLinkUrl = `halalswipe://barakah-room/join?token=${params.inviteToken}`;
    const formattedDate = params.scheduledAt.toUTCString();

    await sendEmail({
      to: params.waliEmail,
      subject: `Barakah Room Invitation: Join ${params.hostName}'s Family Introduction on HalalSwipe`,
      text:
        `Assalamu Alaikum ${params.waliName},\n\n` +
        `${params.hostName} has invited you as a Wali / Chaperone (${params.waliRelationship}) to join a supervised Barakah Room video meeting on HalalSwipe.\n\n` +
        `Date & Time: ${formattedDate}\n` +
        `Duration: ${params.durationMin} minutes\n` +
        `Agenda: ${params.agendaNote}\n\n` +
        `No account registration is required. Open the link below and verify with a one-time code sent to this email:\n` +
        `Web Link: ${webJoinUrl}\n` +
        `App Link: ${deepLinkUrl}\n\n` +
        `Privacy Notice: Only the two match participants and you (verified via this email) can join this room.\n\n` +
        `JazakAllahu Khayran,\nTeam HalalSwipe`,
      html:
        `<p>Assalamu Alaikum <strong>${params.waliName}</strong>,</p>` +
        `<p><strong>${params.hostName}</strong> has invited you as a <strong>Wali / Chaperone (${params.waliRelationship})</strong> to join a supervised Barakah Room video meeting on <strong>HalalSwipe</strong>.</p>` +
        `<ul>` +
        `<li><strong>Date &amp; Time:</strong> ${formattedDate}</li>` +
        `<li><strong>Duration:</strong> ${params.durationMin} minutes</li>` +
        `<li><strong>Agenda:</strong> ${params.agendaNote}</li>` +
        `</ul>` +
        `<p><strong>No account registration is required.</strong> Click below and enter the 6-digit verification code sent to this email:</p>` +
        `<p><a href="${webJoinUrl}" style="display:inline-block;padding:12px 20px;background:#059669;color:#ffffff;text-decoration:none;border-radius:8px;font-weight:600;">Join Barakah Room</a></p>` +
        `<p style="font-size:12px;color:#64748b;">Or open in app: <a href="${deepLinkUrl}">${deepLinkUrl}</a></p>` +
        `<p style="font-size:12px;color:#64748b;">Privacy Notice: Only the two match participants and the invited Wali verified via this email can join this room.</p>` +
        `<p>JazakAllahu Khayran,<br/>Team HalalSwipe</p>`,
    });
  }
}
