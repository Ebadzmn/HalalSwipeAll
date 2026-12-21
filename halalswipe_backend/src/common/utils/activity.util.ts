import { User } from '../../database/models';
import { env } from '../../config/env.config';

const DAY_MS = 24 * 60 * 60 * 1000;
const TOUCH_INTERVAL_MS = 10 * 60 * 1000;
const lastTouched = new Map<string, number>();

/** Records that the user was just active. Throttled so it is at most one write per 10 minutes. */
export function touchActivity(userId: string): void {
  const now = Date.now();
  const prev = lastTouched.get(userId) ?? 0;
  if (now - prev < TOUCH_INTERVAL_MS) return;
  lastTouched.set(userId, now);
  User.updateOne({ _id: userId }, { $set: { lastActiveAt: new Date(now) } }).catch(() => lastTouched.delete(userId));
}

export function daysSince(date?: Date | string | null): number | null {
  if (!date) return null;
  return (Date.now() - new Date(date).getTime()) / DAY_MS;
}

export type ActivityBucket = 'ACTIVE_TODAY' | 'ACTIVE_WEEK' | 'ACTIVE_MONTH' | 'INACTIVE';

export interface ActivityInfo {
  bucket: ActivityBucket;
  label: string;
  days: number | null;
  /** past INACTIVE_HIDE_DAYS: removed from discovery */
  dormant: boolean;
  /** past INACTIVE_DEMOTE_DAYS: ranked lower in discovery */
  demoted: boolean;
}

/** Accounts without a lastActiveAt (legacy) are treated as active; never hidden on missing data. */
export function activityInfo(lastActiveAt?: Date | string | null): ActivityInfo {
  const days = daysSince(lastActiveAt);
  if (days === null) return { bucket: 'ACTIVE_WEEK', label: 'Active recently', days: null, dormant: false, demoted: false };

  let bucket: ActivityBucket;
  let label: string;
  if (days < 1) { bucket = 'ACTIVE_TODAY'; label = 'Active today'; }
  else if (days <= 7) { bucket = 'ACTIVE_WEEK'; label = 'Active this week'; }
  else if (days <= 30) { bucket = 'ACTIVE_MONTH'; label = 'Active this month'; }
  else { bucket = 'INACTIVE'; label = 'Inactive for a while'; }

  return { bucket, label, days, dormant: days >= env.INACTIVE_HIDE_DAYS, demoted: days >= env.INACTIVE_DEMOTE_DAYS };
}
