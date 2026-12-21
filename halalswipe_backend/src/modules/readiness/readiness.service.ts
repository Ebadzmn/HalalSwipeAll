import { Profile, User } from '../../database/models';
import { env } from '../../config/env.config';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { NotFoundError } from '../../common/errors/not-found.error';
import { evaluateIntentBadge } from '../../common/utils/intent-badge.util';
import { READINESS_QUESTIONS, CATEGORY_LABELS, CATEGORY_ADVICE, ReadinessCategory } from './readiness.questions';

const DAY_MS = 24 * 60 * 60 * 1000;

export class ReadinessService {
  /** Questions without scores, so answers cannot be reverse-engineered from the payload. */
  getQuestions() {
    return {
      total: READINESS_QUESTIONS.length,
      questions: READINESS_QUESTIONS.map((q) => ({
        id: q.id,
        category: q.category,
        categoryLabel: CATEGORY_LABELS[q.category],
        text: q.text,
        options: q.options.map((o) => o.text),
      })),
    };
  }

  private levelFor(score: number): 'EXPLORING' | 'GETTING_READY' | 'READY' {
    if (score >= 70) return 'READY';
    if (score >= 40) return 'GETTING_READY';
    return 'EXPLORING';
  }

  private buildResult(profile: any) {
    const categories: Record<string, number> = profile.readinessCategories || {};
    const advice = (Object.keys(CATEGORY_LABELS) as ReadinessCategory[])
      .filter((c) => (categories[c] ?? 100) < 50)
      .map((c) => ({ category: c, label: CATEGORY_LABELS[c], tip: CATEGORY_ADVICE[c] }));
    const takenAt: Date | undefined = profile.readinessTakenAt;
    return {
      taken: profile.readinessScore !== undefined && profile.readinessScore !== null,
      score: profile.readinessScore ?? null,
      level: profile.readinessLevel ?? null,
      categories: Object.entries(categories).map(([key, score]) => ({
        key,
        label: CATEGORY_LABELS[key as ReadinessCategory] || key,
        score,
      })),
      advice,
      takenAt: takenAt ?? null,
      nextRetakeAt: takenAt ? new Date(takenAt.getTime() + env.READINESS_RETAKE_DAYS * DAY_MS) : null,
    };
  }

  async submit(userId: string, answers: { questionId: string; optionIndex: number }[]) {
    const profile = await Profile.findOne({ userId });
    if (!profile) throw new NotFoundError('Profile not found');

    if (profile.readinessTakenAt) {
      const next = profile.readinessTakenAt.getTime() + env.READINESS_RETAKE_DAYS * DAY_MS;
      if (Date.now() < next) {
        throw new BadRequestError(`You can retake the quiz after ${new Date(next).toDateString()}`);
      }
    }

    const byId = new Map(answers.map((a) => [a.questionId, a.optionIndex]));
    const totals: Record<string, { earned: number; max: number }> = {};
    for (const q of READINESS_QUESTIONS) {
      const idx = byId.get(q.id);
      if (idx === undefined || !q.options[idx]) throw new BadRequestError('Please answer every question');
      const t = (totals[q.category] ||= { earned: 0, max: 0 });
      t.earned += q.options[idx].score;
      t.max += 3;
    }

    const categories: Record<string, number> = {};
    let earned = 0;
    let max = 0;
    for (const [cat, t] of Object.entries(totals)) {
      categories[cat] = Math.round((t.earned / t.max) * 100);
      earned += t.earned;
      max += t.max;
    }
    const score = Math.round((earned / max) * 100);

    profile.readinessScore = score;
    profile.readinessLevel = this.levelFor(score);
    profile.readinessCategories = categories;
    profile.readinessTakenAt = new Date();
    profile.markModified('readinessCategories');
    await profile.save();

    return this.getStatus(userId);
  }

  async saveIntentStatement(userId: string, statement: string) {
    const profile = await Profile.findOne({ userId });
    if (!profile) throw new NotFoundError('Profile not found');
    profile.intentStatement = statement.trim();
    await profile.save();
    return this.getStatus(userId);
  }

  async getStatus(userId: string) {
    const [profile, user] = await Promise.all([
      Profile.findOne({ userId }),
      User.findById(userId).select('lastActiveAt'),
    ]);
    if (!profile) throw new NotFoundError('Profile not found');

    const badge = evaluateIntentBadge(profile, user?.lastActiveAt);
    return {
      readiness: this.buildResult(profile),
      intentBadge: { ...badge, intentStatement: profile.intentStatement || '' },
      showLastActive: profile.showLastActive !== false,
    };
  }
}
