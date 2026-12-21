import cron from 'node-cron';
import { User, Match } from '../database/models';
import { env } from '../config/env.config';
import { logger } from '../config/logger';
import { daysSince } from '../common/utils/activity.util';
import { sendEmail } from '../common/utils/email.util';
import { NotificationService } from '../modules/notifications/notification.service';

const notifications = new NotificationService();

/**
 * Daily inactivity pass:
 *  1. Re-engagement: push after INACTIVE_PUSH_DAYS, email after INACTIVE_EMAIL_DAYS (once per inactivity spell).
 *  2. Stalled matches: when one side has been away MATCH_STALL_DAYS, tell the active partner once.
 * Discovery hiding/demotion is not done here; it is evaluated live in the feed from lastActiveAt.
 */
export async function runInactivityJob(): Promise<{ pushed: number; emailed: number; stalledNotified: number }> {
  const stats = { pushed: 0, emailed: 0, stalledNotified: 0 };
  const now = Date.now();
  const DAY = 24 * 60 * 60 * 1000;

  // Grace period for legacy accounts that have never been tracked
  await User.updateMany({ lastActiveAt: { $exists: false } }, { $set: { lastActiveAt: new Date() } });

  const minDays = Math.min(env.INACTIVE_PUSH_DAYS, env.INACTIVE_EMAIL_DAYS);
  const inactive = await User.find({
    role: 'USER',
    lastActiveAt: { $lte: new Date(now - minDays * DAY) },
  }).select('email lastActiveAt lastPushReminderAt lastEmailReminderAt');

  for (const user of inactive) {
    const days = daysSince(user.lastActiveAt) ?? 0;
    const spellStart = user.lastActiveAt!.getTime();

    if (days >= env.INACTIVE_PUSH_DAYS && (!user.lastPushReminderAt || user.lastPushReminderAt.getTime() < spellStart)) {
      await notifications.sendPushNotification(
        user._id.toString(),
        'Your matches are waiting',
        'It has been a while. Come back and see your new curated matches, insha\'Allah.',
        { type: 'INACTIVITY_REMINDER' },
      );
      user.lastPushReminderAt = new Date();
      stats.pushed++;
    }

    if (days >= env.INACTIVE_EMAIL_DAYS && (!user.lastEmailReminderAt || user.lastEmailReminderAt.getTime() < spellStart)) {
      const text = `Assalamu Alaikum,\n\nWe have not seen you on HalalSwipe for ${Math.floor(days)} days. Your curated matches and conversations are waiting for you.\n\nNote: profiles that stay inactive for ${env.INACTIVE_HIDE_DAYS} days are hidden from discovery until you return.\n\nHalalSwipe`;
      await sendEmail({
        to: user.email,
        subject: 'We miss you on HalalSwipe',
        text,
        html: `<div style="font-family:Arial,sans-serif;max-width:460px;margin:auto"><h2 style="color:#7b1030">HalalSwipe</h2><p>Assalamu Alaikum,</p><p>We have not seen you for <b>${Math.floor(days)} days</b>. Your curated matches and conversations are waiting for you.</p><p style="color:#666;font-size:13px">Profiles that stay inactive for ${env.INACTIVE_HIDE_DAYS} days are hidden from discovery until you return.</p></div>`,
      });
      user.lastEmailReminderAt = new Date();
      stats.emailed++;
    }

    if (user.isModified()) await user.save();
  }

  // Stalled matches: tell the active partner once per inactivity spell
  const stallCutoff = now - env.MATCH_STALL_DAYS * DAY;
  const matches = await Match.find({ status: 'ACTIVE' });
  for (const match of matches) {
    const [u1, u2] = await Promise.all([
      User.findById(match.user1Id).select('lastActiveAt'),
      User.findById(match.user2Id).select('lastActiveAt'),
    ]);
    if (!u1 || !u2) continue;

    const pairs: Array<[typeof u1, typeof u2]> = [[u1, u2], [u2, u1]]; // [inactive, partner]
    for (const [away, partner] of pairs) {
      const awayAt = away.lastActiveAt?.getTime();
      if (!awayAt || awayAt > stallCutoff) continue;
      if (match.stalledNotifiedAt && match.stalledNotifiedAt.getTime() > awayAt) continue;

      const awayDays = Math.floor(daysSince(away.lastActiveAt) ?? 0);
      await notifications.sendPushNotification(
        partner._id.toString(),
        'Your match has been quiet',
        `Your match has not been active for ${awayDays} days. You can keep the conversation open or explore new matches.`,
        { type: 'MATCH_STALLED', matchId: match._id.toString() },
      );
      match.stalledNotifiedAt = new Date();
      await match.save();
      stats.stalledNotified++;
      break;
    }
  }

  logger.info(`Inactivity job finished: ${JSON.stringify(stats)}`);
  return stats;
}

export function startInactivityJob(): void {
  if (env.INACTIVITY_JOB_ENABLED !== 'true') {
    logger.info('Inactivity job disabled (INACTIVITY_JOB_ENABLED=false)');
    return;
  }
  if (!cron.validate(env.INACTIVITY_JOB_CRON)) {
    logger.warn(`Invalid INACTIVITY_JOB_CRON "${env.INACTIVITY_JOB_CRON}", job not started`);
    return;
  }
  cron.schedule(env.INACTIVITY_JOB_CRON, () => {
    runInactivityJob().catch((err) => logger.error(`Inactivity job failed: ${(err as Error).message}`));
  });
  logger.info(`Inactivity job scheduled: ${env.INACTIVITY_JOB_CRON}`);
}
