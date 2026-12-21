import { IProfile } from '../../database/models';

/**
 * Dealbreaker engine.
 *
 * The app stores dealbreakers as human labels (e.g. "Smoking / Vaping"), while older
 * code used machine codes (NON_SMOKER, NO_CHILDREN). Everything is normalised to
 * a canonical code here so both forms keep working.
 */
export type DealbreakerCode =
  | 'SMOKING'
  | 'IRREGULAR_SALAH'
  | 'NON_HALAL_DIET'
  | 'NO_RELOCATION'
  | 'IN_LAWS'
  | 'MARITAL_STATUS'
  | 'HAS_CHILDREN'
  | 'NO_MARRIAGE_INTENT';

export function normalizeDealbreaker(raw: string): DealbreakerCode | null {
  const v = (raw || '').toLowerCase();
  if (/smok|vap|shisha|non_smoker|drink|alcohol/.test(v)) return 'SMOKING';
  if (/salah|prayer|pray/.test(v)) return 'IRREGULAR_SALAH';
  if (/halal|diet/.test(v)) return 'NON_HALAL_DIET';
  if (/relocat/.test(v)) return 'NO_RELOCATION';
  if (/in-?law|living/.test(v)) return 'IN_LAWS';
  if (/marital|prior marriage/.test(v)) return 'MARITAL_STATUS';
  if (/child/.test(v)) return 'HAS_CHILDREN';
  if (/intent|serious|timeline/.test(v)) return 'NO_MARRIAGE_INTENT';
  return null;
}

export function normalizeDealbreakers(list?: string[]): DealbreakerCode[] {
  const out = new Set<DealbreakerCode>();
  for (const item of list || []) {
    const code = normalizeDealbreaker(item);
    if (code) out.add(code);
  }
  return [...out];
}

/**
 * Returns a human-readable reason when `subject` violates `code` (from the point of view of
 * someone holding that dealbreaker), or null when it is fine / unknown.
 * Missing data never counts as a violation (we only hide on evidence).
 */
export function violation(code: DealbreakerCode, subject: Partial<IProfile>, holder: Partial<IProfile>): string | null {
  switch (code) {
    case 'SMOKING': {
      const pref = (subject.smokePreference || '').toLowerCase();
      if (subject.smokesOrDrinks === true || /occasion|shisha|quit/.test(pref)) return 'Smoking / vaping';
      return null;
    }
    case 'IRREGULAR_SALAH': {
      const prayer = (subject.prayerFrequency || '').toLowerCase();
      const level = String(subject.practicingLevel || '').toUpperCase();
      if (/sometimes|weekend|learning|striving/.test(prayer) || level === 'SOMETIMES_PRAYING' || level === 'REVERT_LEARNING') {
        return 'Irregular prayers';
      }
      return null;
    }
    case 'NON_HALAL_DIET': {
      const diet = (subject.dietPreference || '').toLowerCase();
      if (subject.eatsHalalStrictly === false || /at home/.test(diet)) return 'Not strictly halal diet';
      return null;
    }
    case 'NO_RELOCATION': {
      const r = (subject.relocationWillingness || '').toLowerCase();
      if (/not_willing|prefer staying|not willing/.test(r)) return 'Unwilling to relocate';
      return null;
    }
    case 'IN_LAWS': {
      const a = (holder.livingArrangement || '').toLowerCase();
      const b = (subject.livingArrangement || '').toLowerCase();
      const fam = (s: string) => /family|parent|in-?law/.test(s);
      const ind = (s: string) => /independent|own home/.test(s);
      if ((fam(a) && ind(b)) || (ind(a) && fam(b))) return 'Different living-arrangement expectations';
      return null;
    }
    case 'MARITAL_STATUS': {
      const a = (holder.maritalStatus || '').toLowerCase();
      const b = (subject.maritalStatus || '').toLowerCase();
      if (a && b && a !== b) return 'Different marital history';
      return null;
    }
    case 'HAS_CHILDREN':
      return subject.hasChildren === true ? 'Has children' : null;
    case 'NO_MARRIAGE_INTENT': {
      const t = (subject.marriageTimeline || '').toLowerCase();
      if (!t || /1\s*-\s*2 years|flexible/.test(t)) return 'No clear marriage intention';
      return null;
    }
  }
}

export interface DealbreakerResult {
  blocked: boolean;
  reasons: string[]; // why the candidate was blocked (for logs / debugging only)
}

/**
 * Mutual check: the candidate must not violate the user's dealbreakers, and the user
 * must not violate the candidate's dealbreakers.
 */
export function checkDealbreakers(user: Partial<IProfile>, candidate: Partial<IProfile>): DealbreakerResult {
  const reasons: string[] = [];

  for (const code of normalizeDealbreakers(user.dealbreakers)) {
    const v = violation(code, candidate, user);
    if (v) reasons.push(`You: ${v}`);
  }
  for (const code of normalizeDealbreakers(candidate.dealbreakers)) {
    const v = violation(code, user, candidate);
    if (v) reasons.push(`Them: ${v}`);
  }

  return { blocked: reasons.length > 0, reasons };
}
