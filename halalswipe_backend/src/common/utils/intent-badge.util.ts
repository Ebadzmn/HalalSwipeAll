import { IProfile } from '../../database/models';
import { activityInfo } from './activity.util';

export interface IntentCheck {
  key: string;
  label: string;
  passed: boolean;
  hint: string;
}

export interface IntentBadgeResult {
  verified: boolean;
  checks: IntentCheck[];
}

/**
 * Verified Intent badge. Computed live from the profile, never stored, so it is
 * removed automatically the moment any condition stops being true (e.g. the user
 * changes their timeline to "Flexible", or goes inactive).
 */
export function evaluateIntentBadge(profile: Partial<IProfile>, lastActiveAt?: Date | null): IntentBadgeResult {
  const timeline = (profile.marriageTimeline || '').toLowerCase();
  const checks: IntentCheck[] = [
    {
      key: 'timeline',
      label: 'Clear marriage timeline',
      passed: !!timeline && !/flexible|1\s*-\s*2 years/.test(timeline),
      hint: 'Set a marriage timeline of within about a year in "Looking For".',
    },
    {
      key: 'readiness',
      label: 'Marriage readiness quiz',
      passed: profile.readinessLevel === 'READY' || profile.readinessLevel === 'GETTING_READY',
      hint: 'Take the readiness quiz and reach "Getting Ready" or above.',
    },
    {
      key: 'identity',
      label: 'Identity verified',
      passed: profile.verificationStatus === 'APPROVED',
      hint: 'Complete ID and selfie verification.',
    },
    {
      key: 'family',
      label: 'Family / Wali involvement',
      passed: !!(profile.waliName || profile.waliEmail || profile.waliInvolvement),
      hint: 'Add your Wali details or your Wali involvement preference.',
    },
    {
      key: 'statement',
      label: 'Personal intent statement',
      passed: (profile.intentStatement || '').trim().length >= 30,
      hint: 'Write a short statement (30+ characters) on why you are ready for marriage.',
    },
    {
      key: 'active',
      label: 'Recently active',
      passed: !activityInfo(lastActiveAt).demoted,
      hint: 'Open the app regularly. The badge pauses while an account is inactive.',
    },
  ];
  return { verified: checks.every((c) => c.passed), checks };
}
