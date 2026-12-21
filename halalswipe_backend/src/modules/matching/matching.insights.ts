import { IProfile } from '../../database/models';
import { geminiJson } from '../../common/utils/gemini.util';
import { CompatibilityReason } from './matching.algorithm';

const cache = new Map<string, { at: number; starters: string[] }>();
const TTL_MS = 24 * 60 * 60 * 1000;

function firstName(fullName?: string): string {
  return (fullName || '').trim().split(/\s+/)[0] || 'there';
}

/** Template starters built only from real profile data (used when Gemini is unavailable). */
function fallbackStarters(user: Partial<IProfile>, cand: Partial<IProfile>): string[] {
  const out: string[] = [];
  const ui = (user.interests || []).map((i) => i.toLowerCase());
  const shared = (cand.interests || []).filter((i) => ui.includes(i.toLowerCase()));
  if (shared.length) {
    out.push(`Assalamu Alaikum! I noticed we both enjoy ${shared[0]}. What do you love most about it?`);
  } else if (cand.interests?.length) {
    out.push(`Assalamu Alaikum! I saw you're into ${cand.interests[0]}. How did you get started with that?`);
  }
  if (cand.profession && cand.profession !== 'Not Set') {
    out.push(`Assalamu Alaikum! Your work as ${cand.profession} sounds interesting. What does a typical week look like for you?`);
  }
  out.push('Assalamu Alaikum! What values do you most want to build a marital home upon, insha\'Allah?');
  if (cand.marriageTimeline) {
    out.push(`I saw you're hoping to marry ${cand.marriageTimeline.toLowerCase()}. What would make you feel ready for that step?`);
  }
  return out.slice(0, 3);
}

/**
 * Conversation starters tailored to this specific pair. Cached per pair for 24h.
 */
export async function getConversationStarters(
  user: Partial<IProfile> & { userId?: any },
  cand: Partial<IProfile> & { userId?: any },
  reasons: CompatibilityReason[],
): Promise<string[]> {
  const key = `${user.userId?._id || user.userId}:${cand.userId?._id || cand.userId}`;
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < TTL_MS) return hit.starters;

  const brief = (p: Partial<IProfile>) => ({
    firstName: firstName(p.fullName),
    profession: p.profession,
    interests: p.interests,
    prayer: p.prayerFrequency || p.practicingLevel,
    quran: p.quranHabit,
    marriageTimeline: p.marriageTimeline,
    living: p.livingArrangement,
    bio: p.bio,
  });

  let starters: string[];
  try {
    const res = await geminiJson<{ starters: string[] }>({
      system:
        'You write respectful, halal conversation starters for two Muslims who matched on a marriage-focused app. ' +
        'Each starter is 1-2 sentences, warm, specific to the pair, starts or fits an "Assalamu Alaikum" opener, ' +
        'has no flirting or physical compliments, and ends with an open question. ' +
        'Only use facts given in the input; never invent details. Write in English.',
      prompt: JSON.stringify({
        me: brief(user),
        them: brief(cand),
        whatYouHaveInCommon: reasons.filter((r) => r.status !== 'low').map((r) => r.note),
        task: 'Write exactly 3 different conversation starters from "me" to "them".',
      }),
      schema: {
        type: 'OBJECT',
        properties: { starters: { type: 'ARRAY', items: { type: 'STRING' } } },
        required: ['starters'],
      },
    });
    starters = (res.starters || []).map(String).filter(Boolean).slice(0, 3);
    if (!starters.length) throw new Error('no starters');
  } catch (err) {
    console.error('Conversation starters: Gemini unavailable, using template:', (err as Error).message);
    starters = fallbackStarters(user, cand);
    // short cache for fallbacks so we retry Gemini soon
    cache.set(key, { at: Date.now() - TTL_MS + 10 * 60 * 1000, starters });
    return starters;
  }

  cache.set(key, { at: Date.now(), starters });
  return starters;
}
