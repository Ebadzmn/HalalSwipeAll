import cron from 'node-cron';
import { BarakahMeeting, Match, Profile } from '../database/models';
import { env } from '../config/env.config';
import { logger } from '../config/logger';
import { sendEmail } from '../common/utils/email.util';
import { NotificationService } from '../modules/notifications/notification.service';

const notifications = new NotificationService();

const MINUTE = 60 * 1000;
const HOUR = 60 * MINUTE;
/** Don't send the 24h reminder right after someone scheduled the meeting. */
const MIN_AGE_FOR_24H_REMINDER = HOUR;

type ReminderKind = '24h' | '1h';

function escapeHtml(value: string): string {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

/**
 * Atomically claims one due meeting for a reminder kind, so two server
 * instances (or overlapping runs) never send the same reminder twice.
 */
async function claimNext(kind: ReminderKind, now: number) {
  const base = {
    isCompleted: false,
    cancelledAt: { $exists: false },
  };

  if (kind === '1h') {
    return BarakahMeeting.findOneAndUpdate(
      {
        ...base,
        reminder1hSentAt: { $exists: false },
        scheduledAt: { $gt: new Date(now), $lte: new Date(now + HOUR) },
      },
      // A meeting reminded at 1h never needs the 24h reminder afterwards.
      { $set: { reminder1hSentAt: new Date(now), reminder24hSentAt: new Date(now) } },
      { new: true },
    );
  }

  return BarakahMeeting.findOneAndUpdate(
    {
      ...base,
      reminder24hSentAt: { $exists: false },
      scheduledAt: { $gt: new Date(now + HOUR), $lte: new Date(now + 24 * HOUR) },
      createdAt: { $lte: new Date(now - MIN_AGE_FOR_24H_REMINDER) },
    },
    { $set: { reminder24hSentAt: new Date(now) } },
    { new: true },
  );
}

async function sendReminders(meeting: any, kind: ReminderKind) {
  const match = await Match.findById(meeting.matchId).select('user1Id user2Id status').lean();
  if (!match || match.status !== 'ACTIVE') return;

  const userIds = [match.user1Id.toString(), match.user2Id.toString()];
  const profiles = await Profile.find({ userId: { $in: userIds } }).select('userId fullName').lean();
  const nameOf = (id: string) => profiles.find((p) => p.userId.toString() === id)?.fullName || 'your match';

  const when = kind === '1h' ? 'in about 1 hour' : 'in about 24 hours';
  for (const uid of userIds) {
    const partner = nameOf(userIds.find((x) => x !== uid)!);
    await notifications.sendPushNotification(
      uid,
      'Barakah Room reminder',
      `Your family meeting with ${partner} starts ${when}, insha'Allah. Open the roadmap to join.`,
      {
        type: 'BARAKAH_REMINDER',
        matchId: match._id.toString(),
        meetingId: meeting._id.toString(),
        reminder: kind,
      },
    );
  }

  if (meeting.waliEmail) {
    const waliName = meeting.waliName || 'Guardian';
    const startsUtc = new Date(meeting.scheduledAt).toUTCString();
    const text =
      `Assalamu Alaikum ${waliName},\n\n` +
      `This is a reminder that the Barakah Room family meeting starts ${when}.\n\n` +
      `Time: ${startsUtc}\nDuration: ${meeting.durationMin} minutes\n\n` +
      `To join, open the "Join Barakah Room" button in your original invitation email and verify with the one-time code. ` +
      `The join page shows the time in your own time zone.\n\n` +
      `JazakAllahu Khayran,\nTeam HalalSwipe`;
    const html =
      `<div style="font-family:Arial,sans-serif;max-width:480px;margin:auto">` +
      `<h2 style="color:#8c1436">Barakah Room reminder</h2>` +
      `<p>Assalamu Alaikum <strong>${escapeHtml(waliName)}</strong>,</p>` +
      `<p>The family meeting you were invited to as Wali / chaperone starts <strong>${when}</strong>.</p>` +
      `<ul><li><strong>Time:</strong> ${escapeHtml(startsUtc)}</li>` +
      `<li><strong>Duration:</strong> ${meeting.durationMin} minutes</li></ul>` +
      `<p>To join, use the <strong>Join Barakah Room</strong> button in your original invitation email and verify with the one-time code. The join page shows the time in your own time zone.</p>` +
      `<p>JazakAllahu Khayran,<br/>Team HalalSwipe</p></div>`;
    await sendEmail({ to: meeting.waliEmail, subject: `Reminder: Barakah Room meeting ${when}`, text, html });
  }
}

/** Sends due 24h and 1h reminders. Safe to run often; each reminder goes out once. */
export async function runBarakahReminderJob(): Promise<{ sent24h: number; sent1h: number }> {
  const stats = { sent24h: 0, sent1h: 0 };
  const now = Date.now();

  for (const kind of ['1h', '24h'] as ReminderKind[]) {
    // Bounded loop: at most 200 meetings per kind per run.
    for (let i = 0; i < 200; i++) {
      const meeting = await claimNext(kind, now);
      if (!meeting) break;
      try {
        await sendReminders(meeting, kind);
        if (kind === '1h') stats.sent1h++;
        else stats.sent24h++;
      } catch (err) {
        logger.warn(`Barakah reminder (${kind}) failed for meeting ${meeting._id}: ${err}`);
      }
    }
  }
  return stats;
}

export function startBarakahReminderJob(): void {
  if (!env.BARAKAH_REMINDER_JOB_ENABLED) {
    logger.info('Barakah reminder job disabled (BARAKAH_REMINDER_JOB_ENABLED=false)');
    return;
  }
  cron.schedule('*/5 * * * *', () => {
    runBarakahReminderJob()
      .then((s) => {
        if (s.sent1h || s.sent24h) logger.info(`Barakah reminders sent: 24h=${s.sent24h}, 1h=${s.sent1h}`);
      })
      .catch((err) => logger.error(`Barakah reminder job failed: ${err}`));
  });
  logger.info('Barakah reminder job scheduled: every 5 minutes');
}
