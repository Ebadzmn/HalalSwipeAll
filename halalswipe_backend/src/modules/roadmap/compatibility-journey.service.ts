import { Match, Profile, TopicAnswer, CompatibilitySnapshot } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { ForbiddenError } from '../../common/errors/forbidden.error';
import { MatchingAlgorithm } from '../matching/matching.algorithm';
import { geminiJson } from '../../common/utils/gemini.util';
import { Stage4TopicKey } from './roadmap.interface';
import { TOPIC_QUESTIONS, TOPIC_TITLES, questionAlignment, labelFor, TopicQuestion } from './topic-questions';

const ALL_TOPICS = Object.keys(TOPIC_QUESTIONS) as Stage4TopicKey[];
const POINTS_PER_TOPIC = 5; // max swing of a single topic (+/-)
const MAX_TOTAL_ADJUSTMENT = 25; // topics can move the base score by at most +/-25

const round1 = (n: number) => Math.round(n * 10) / 10;
const clamp = (n: number, lo: number, hi: number) => Math.max(lo, Math.min(hi, n));

interface TopicResult {
  topicKey: Stage4TopicKey;
  alignment: number;
  label: string;
  delta: number;
  questions: Array<{ id: string; text: string; mine: string; theirs: string; alignment: number; critical: boolean }>;
}

export class CompatibilityJourneyService {
  private async authorize(userId: string, matchId: string) {
    const match = await Match.findById(matchId);
    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match not found or unauthorized');
    }
    const profiles = await Profile.find({ userId: { $in: [match.user1Id, match.user2Id] } }).lean();
    if (profiles.length < 2 || profiles[0].gender === profiles[1].gender) {
      throw new ForbiddenError('Same-gender roadmap journeys are not permitted');
    }
    return { match, profiles };
  }

  private assertTopic(topic: string): Stage4TopicKey {
    if (!(ALL_TOPICS as string[]).includes(topic)) throw new BadRequestError('Unknown topic');
    return topic as Stage4TopicKey;
  }

  private isComplete(questions: TopicQuestion[], answers?: Record<string, number>): boolean {
    return !!answers && questions.every((q) => Number.isInteger(answers[q.id]) && !!q.options[answers[q.id]]);
  }

  /** Topics where BOTH people finished the questions, scored from their answers. */
  private async computeTopics(matchId: string, user1: string, user2: string, viewerId?: string): Promise<TopicResult[]> {
    const docs = await TopicAnswer.find({ matchId }).lean();
    const results: TopicResult[] = [];

    for (const topic of ALL_TOPICS) {
      const qs = TOPIC_QUESTIONS[topic];
      const a = docs.find((d) => d.topicKey === topic && d.userId.toString() === user1);
      const b = docs.find((d) => d.topicKey === topic && d.userId.toString() === user2);
      if (!this.isComplete(qs, a?.answers) || !this.isComplete(qs, b?.answers)) continue;

      const viewerIsUser1 = !viewerId || viewerId === user1;
      const details = qs.map((q) => {
        const av = a!.answers[q.id];
        const bv = b!.answers[q.id];
        return {
          id: q.id,
          text: q.text,
          mine: q.options[viewerIsUser1 ? av : bv],
          theirs: q.options[viewerIsUser1 ? bv : av],
          alignment: questionAlignment(q, av, bv),
          critical: !!q.critical,
        };
      });
      const alignment = Math.round(details.reduce((s, d) => s + d.alignment, 0) / details.length);
      results.push({
        topicKey: topic,
        alignment,
        label: labelFor(alignment),
        delta: round1(((alignment - 50) / 50) * POINTS_PER_TOPIC),
        questions: details,
      });
    }
    return results;
  }

  private noteFor(t: TopicResult): string {
    const diff = t.questions.find((q) => q.alignment < 85);
    if (!diff) return `You both gave aligned answers (e.g. "${t.questions[0].mine}")`;
    if (t.label === 'CLOSE') return `Close: "${diff.mine}" vs "${diff.theirs}"`;
    return `You chose "${diff.mine}" while they chose "${diff.theirs}"`;
  }

  async getTopicQuestions(userId: string, matchId: string, topicInput: string) {
    const topic = this.assertTopic(topicInput);
    const { match } = await this.authorize(userId, matchId);
    const user1 = match.user1Id.toString();
    const user2 = match.user2Id.toString();
    const partnerId = userId === user1 ? user2 : user1;
    const qs = TOPIC_QUESTIONS[topic];

    const [mine, theirs] = await Promise.all([
      TopicAnswer.findOne({ matchId, topicKey: topic, userId }).lean(),
      TopicAnswer.findOne({ matchId, topicKey: topic, userId: partnerId }).lean(),
    ]);
    const myAnswered = this.isComplete(qs, mine?.answers);
    const partnerAnswered = this.isComplete(qs, theirs?.answers);

    const revealed = myAnswered && partnerAnswered;
    const result = revealed ? (await this.computeTopics(matchId, user1, user2, userId)).find((t) => t.topicKey === topic) : undefined;

    return {
      topicKey: topic,
      title: TOPIC_TITLES[topic],
      questions: qs.map((q) => ({ id: q.id, text: q.text, options: q.options, critical: !!q.critical })),
      myAnswers: mine?.answers || {},
      myNote: mine?.note || '',
      myAnswered,
      partnerAnswered,
      // The partner's answers stay hidden until both of you have answered
      revealed,
      result: result
        ? { alignment: result.alignment, label: result.label, delta: result.delta, questions: result.questions }
        : null,
    };
  }

  async submitAnswers(userId: string, matchId: string, topicInput: string, answers: Record<string, number>, note?: string) {
    const topic = this.assertTopic(topicInput);
    const { match } = await this.authorize(userId, matchId);
    const qs = TOPIC_QUESTIONS[topic];
    if (!this.isComplete(qs, answers)) throw new BadRequestError('Please answer every question for this topic');

    const clean: Record<string, number> = {};
    for (const q of qs) clean[q.id] = answers[q.id];

    await TopicAnswer.findOneAndUpdate(
      { matchId, topicKey: topic, userId },
      { $set: { answers: clean, note: note?.trim() || undefined } },
      { upsert: true, new: true },
    );

    const view = await this.getTopicQuestions(userId, matchId, topic);
    let journey = null;
    if (view.revealed) {
      journey = await this.recalculate(match.id, `TOPIC_ANSWERED:${topic}`);
    }
    return { topic: view, compatibility: journey };
  }

  /**
   * Recomputes the score from the frozen base score + all topics both people have answered, stores a
   * snapshot and builds a per-topic explanation of what changed since the previous snapshot.
   */
  async recalculate(matchId: string, trigger = 'MANUAL') {
    const match = await Match.findById(matchId);
    if (!match) throw new NotFoundError('Match not found');
    const user1 = match.user1Id.toString();
    const user2 = match.user2Id.toString();

    // Freeze the base score once, so later algorithm changes can never be mistaken for topic effects.
    if (match.baseCompatibilityScore === undefined || match.baseCompatibilityScore === null) {
      let base = match.compatibilityScore;
      if (!base) {
        const profiles = await Profile.find({ userId: { $in: [match.user1Id, match.user2Id] } });
        base = profiles.length === 2 ? MatchingAlgorithm.calculateCompatibility(profiles[0], profiles[1]) : 70;
      }
      match.baseCompatibilityScore = base;
      await match.save();
    }
    const baseScore = match.baseCompatibilityScore!;

    // The starting point is part of the history
    let last = await CompatibilitySnapshot.findOne({ matchId }).sort({ version: -1 });
    if (!last) {
      last = await CompatibilitySnapshot.create({
        matchId,
        version: 1,
        score: match.compatibilityScore || baseScore,
        baseScore,
        previousScore: match.compatibilityScore || baseScore,
        trigger: 'INITIAL',
        topics: [],
        warnings: [],
        changes: [],
        summary: 'Starting compatibility from your profiles.',
      });
    }

    const topics = await this.computeTopics(matchId, user1, user2);
    const rawAdjust = topics.reduce((s, t) => s + t.delta, 0);
    const adjustment = clamp(rawAdjust, -MAX_TOTAL_ADJUSTMENT, MAX_TOTAL_ADJUSTMENT);
    const score = clamp(Math.round(baseScore + adjustment), 10, 100);

    const prevTopics = (last.topics as any[]) || [];
    const unchanged =
      topics.length === prevTopics.length &&
      topics.every((t) => {
        const p = prevTopics.find((x) => x.topicKey === t.topicKey);
        return p && Math.abs(p.delta - t.delta) < 0.05;
      });
    if (unchanged && last.version > 1) return this.snapshotView(last);

    const changes = topics
      .map((t) => {
        const prev = prevTopics.find((x) => x.topicKey === t.topicKey);
        const diff = round1(t.delta - (prev?.delta ?? 0));
        return { topicKey: t.topicKey, title: TOPIC_TITLES[t.topicKey], delta: diff, label: t.label, note: this.noteFor(t), t };
      })
      .filter((c) => Math.abs(c.delta) >= 0.05 || !prevTopics.find((x) => x.topicKey === c.topicKey));

    const warnings: string[] = [];
    for (const t of topics) {
      for (const q of t.questions) {
        if (q.critical && q.alignment === 0) {
          warnings.push(`${TOPIC_TITLES[t.topicKey]}: you chose "${q.mine}" while they chose "${q.theirs}" (${q.text}). This is important to discuss early.`);
        }
      }
    }

    const previousScore = last.score;
    const summary = await this.buildSummary(previousScore, score, changes, warnings, adjustment !== rawAdjust);

    const snap = await CompatibilitySnapshot.create({
      matchId,
      version: last.version + 1,
      score,
      baseScore,
      previousScore,
      trigger,
      topics: topics.map((t) => ({ topicKey: t.topicKey, alignment: t.alignment, label: t.label, delta: t.delta })),
      warnings,
      changes: changes.map(({ t: _t, ...rest }) => rest),
      summary,
    });

    match.compatibilityScore = score;
    await match.save();
    return this.snapshotView(snap);
  }

  /** Plain-language summary. Facts come from the data; Gemini only rephrases them, with a template fallback. */
  private async buildSummary(prev: number, next: number, changes: any[], warnings: string[], capped: boolean): Promise<string> {
    const up = changes.filter((c) => c.delta > 0).map((c) => c.title);
    const down = changes.filter((c) => c.delta < 0).map((c) => c.title);
    const list = (a: string[]) => a.join(', ').replace(/, ([^,]*)$/, ' and $1');

    let fallback: string;
    if (next === prev) fallback = `Your compatibility stays at ${next}%.`;
    else {
      fallback = `Your compatibility ${next > prev ? 'rose' : 'dropped'} from ${prev}% to ${next}%.`;
      if (up.length) fallback += ` You grew closer on ${list(up)}.`;
      if (down.length) fallback += ` ${list(down)} ${down.length > 1 ? 'show' : 'shows'} differences worth discussing.`;
    }
    if (warnings.length) fallback += ' Some answers are in direct conflict, so please talk about them early.';
    if (capped) fallback += ' (Topic answers can move the score by at most 25 points.)';

    try {
      const res = await geminiJson<{ summary: string }>({
        system:
          'You explain why a compatibility score changed between two Muslims on a marriage app. Use ONLY the facts provided. ' +
          'Write 2 short, warm, neutral sentences in English. Mention the old and new percentage. Never invent reasons, never judge either person.',
        prompt: JSON.stringify({ previousScore: prev, newScore: next, improved: up, needsDiscussion: down, hasConflictWarnings: warnings.length > 0 }),
        schema: { type: 'OBJECT', properties: { summary: { type: 'STRING' } }, required: ['summary'] },
        temperature: 0.4,
        timeoutMs: 8000,
      });
      if (res.summary) return res.summary + (capped ? ' (Topic answers can move the score by at most 25 points.)' : '');
    } catch {
      /* fall back to the template */
    }
    return fallback;
  }

  private snapshotView(s: any) {
    return {
      version: s.version,
      previousScore: s.previousScore,
      newScore: s.score,
      delta: s.score - s.previousScore,
      baseScore: s.baseScore,
      trigger: s.trigger,
      changes: s.changes || [],
      warnings: s.warnings || [],
      summary: s.summary || '',
      createdAt: s.createdAt,
    };
  }

  /** Everything the app needs: current score, history and the latest explanation + per-topic status. */
  async getJourney(userId: string, matchId: string) {
    const { match } = await this.authorize(userId, matchId);
    const user1 = match.user1Id.toString();
    const user2 = match.user2Id.toString();
    const partnerId = userId === user1 ? user2 : user1;

    const [snapshots, answers] = await Promise.all([
      CompatibilitySnapshot.find({ matchId }).sort({ version: 1 }).lean(),
      TopicAnswer.find({ matchId }).lean(),
    ]);
    const revealed = await this.computeTopics(matchId, user1, user2, userId);

    const topics = ALL_TOPICS.map((topic) => {
      const qs = TOPIC_QUESTIONS[topic];
      const mine = answers.find((a) => a.topicKey === topic && a.userId.toString() === userId);
      const theirs = answers.find((a) => a.topicKey === topic && a.userId.toString() === partnerId);
      const r = revealed.find((t) => t.topicKey === topic);
      return {
        topicKey: topic,
        title: TOPIC_TITLES[topic],
        myAnswered: this.isComplete(qs, mine?.answers),
        partnerAnswered: this.isComplete(qs, theirs?.answers),
        revealed: !!r,
        alignment: r?.alignment ?? null,
        label: r?.label ?? null,
        delta: r?.delta ?? null,
      };
    });

    const latest = snapshots.length > 1 ? this.snapshotView(snapshots[snapshots.length - 1]) : null;
    return {
      currentScore: match.compatibilityScore ?? null,
      baseScore: match.baseCompatibilityScore ?? null,
      history: snapshots.map((s) => ({ version: s.version, score: s.score, trigger: s.trigger, createdAt: s.createdAt })),
      latest,
      topics,
      answeredTopics: topics.filter((t) => t.revealed).length,
      totalTopics: ALL_TOPICS.length,
    };
  }

  /** Manual recalculation (backwards compatible shape + new explanation fields). */
  async recalculateForUser(userId: string, matchId: string) {
    await this.authorize(userId, matchId);
    const before = await CompatibilitySnapshot.findOne({ matchId }).sort({ version: -1 }).lean();
    const view = await this.recalculate(matchId, 'MANUAL');

    // Nothing new since the last calculation: say so instead of repeating the previous change
    if (before && before.version === view.version && view.version > 1) {
      return {
        matchId,
        previousScore: view.newScore,
        newScore: view.newScore,
        delta: 0,
        agreedTopicsCount: 0,
        explanations: ['No new guided topic answers since the last calculation, so your compatibility is unchanged.'],
        changes: [],
        warnings: view.warnings,
        summary: view.summary,
      };
    }
    const strings = [
      ...view.changes.map((c: any) => `${c.title}: ${c.delta >= 0 ? '+' : ''}${c.delta}% (${c.note})`),
      ...view.warnings,
    ];
    return {
      matchId,
      previousScore: view.previousScore,
      newScore: view.newScore,
      delta: view.delta,
      agreedTopicsCount: view.changes.length,
      explanations: strings.length ? strings : ['No new guided topic answers from both of you yet. Answer the topic questions to refine your compatibility.'],
      changes: view.changes,
      warnings: view.warnings,
      summary: view.summary,
    };
  }
}
