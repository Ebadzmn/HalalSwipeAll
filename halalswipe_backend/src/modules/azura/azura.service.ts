import mongoose from 'mongoose';
import { AzuraSession, IProfile, Profile, UserBlock } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { hasMutualLike } from '../../common/utils/match-guard.util';
import { checkDealbreakers } from '../matching/matching.rules';
import { AZURA_SYSTEM_PROMPT, AZURA_RULES } from './azura.prompts';
import { AzuraSettingsService } from './azura.settings.service';
import { env } from '../../config/env.config';

const settingsService = new AzuraSettingsService();

/** The only profile fields that ever leave the server. No names, photos, location or contact details. */
type SharedFields = Pick<
  Partial<IProfile>,
  'prayerFrequency' | 'practicingLevel' | 'marriageTimeline' | 'relocationWillingness' | 'livingArrangement'
>;
function describeProfile(p: SharedFields): string {
  return [
    `- Prayer Habit: ${p.prayerFrequency || p.practicingLevel || 'Not stated'}`,
    `- Marriage Timeline: ${p.marriageTimeline || 'Not stated'}`,
    `- Relocation Preference: ${p.relocationWillingness || 'Not stated'}`,
    `- Living Preference: ${p.livingArrangement || 'Not stated'}`,
  ].join('\n');
}

/** Replaces the match's full name and first name with "my match" before text goes to the AI provider. */
export function redactName(text: string, fullName?: string | null): string {
  const full = (fullName || '').trim();
  if (!full) return text;
  const first = full.split(/\s+/)[0];
  return [full, first]
    .filter((n) => n.length > 1)
    .reduce((out, name) => {
      const escaped = name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      return out.replace(new RegExp(`(?<![\\p{L}\\p{N}])${escaped}(?![\\p{L}\\p{N}])`, 'giu'), 'my match');
    }, text);
}

export class AzuraService {
  /**
   * Main chat interface with Azura Islamic Pre-marital Advisor.
   * Nothing is stored or sent to the AI provider without consent.
   */
  async askAdvisor(
    userId: string,
    prompt: string,
    sessionId?: string,
    targetProfileId?: string,
    category = 'general',
  ) {
    const settings = await settingsService.requireConsent(userId);

    let session =
      sessionId && mongoose.Types.ObjectId.isValid(sessionId)
        ? await AzuraSession.findOne({ _id: sessionId, userId })
        : null;

    const myProfile = await Profile.findOne({ userId }).lean();
    const target = targetProfileId ? await this.getAccessibleTarget(userId, myProfile, targetProfileId) : null;

    // One conversation is about at most one person, so two matches are never mixed together.
    if (session?.targetProfileId && target && session.targetProfileId.toString() !== target._id.toString()) {
      session = null;
    }

    const sharedTarget = settings.shareMatchProfile ? target : null;
    let profileContext = '';
    if (settings.shareMyProfile && myProfile) {
      profileContext += `\n[CURRENT USER PROFILE]\n${describeProfile(myProfile)}\n`;
    }
    if (sharedTarget) {
      profileContext += `\n[TARGET MATCH PROFILE]\n${describeProfile(sharedTarget)}\n`;
    }
    if (target && !(sharedTarget && settings.shareMyProfile)) {
      profileContext +=
        '\nThe user has not shared all profile details with you. Do not assume the missing ones; ask instead.\n';
    }

    // Names stay on our side even when the user typed them, including earlier in this conversation.
    const namedId = target?._id ?? session?.targetProfileId;
    const nameToHide =
      target?.fullName ?? (namedId ? (await Profile.findById(namedId).select('fullName').lean())?.fullName : undefined);

    const userMessage = { role: 'user' as const, content: prompt, createdAt: new Date() };
    const history = [...(session?.messages ?? []).filter((m) => m.role !== 'system'), userMessage]
      .slice(-20)
      .map((m) => ({ role: m.role as string, content: redactName(m.content, nameToHide) }));

    const reservation = await settingsService.reserveMessage(userId);
    let usage = reservation.usage;
    let isFallback = false;
    let result: { reply: string; actionSuggestions: string[] };
    try {
      result = await this.callGemini(`${AZURA_SYSTEM_PROMPT}\n${AZURA_RULES}\n${profileContext}`, history);
    } catch (err) {
      console.error('Azura Gemini error, using fallback:', (err as Error).message);
      isFallback = true;
      result = await this.generateResponse(prompt, sharedTarget);
      usage = await settingsService.refundMessage(userId, reservation.key);
    }

    const newMessages = [
      userMessage,
      {
        role: 'assistant' as const,
        content: result.reply,
        actionSuggestions: result.actionSuggestions,
        createdAt: new Date(),
      },
    ];
    let savedId: string;
    if (session) {
      // If the user deleted this conversation meanwhile, this matches nothing and it stays deleted.
      await AzuraSession.updateOne(
        { _id: session._id, userId },
        {
          $push: { messages: { $each: newMessages } },
          ...(target && !session.targetProfileId ? { $set: { targetProfileId: target._id } } : {}),
        },
      );
      savedId = session._id.toString();
    } else {
      const created = await AzuraSession.create({
        userId,
        targetProfileId: target?._id,
        category,
        messages: newMessages,
      });
      savedId = created._id.toString();
    }

    return {
      sessionId: savedId,
      response: result.reply,
      actionSuggestions: result.actionSuggestions,
      isFallback,
      usage,
    };
  }

  /** Same visibility rules as discovery; an existing mutual match stays accessible. */
  private async getAccessibleTarget(userId: string, me: any, targetProfileId: string) {
    const notFound = () => new NotFoundError('Profile not found');
    if (!me || !mongoose.Types.ObjectId.isValid(targetProfileId)) throw notFound();
    const target = await Profile.findById(targetProfileId).lean();
    if (!target || target.gender === me.gender) throw notFound();

    const targetUserId = target.userId.toString();
    const blocked = await UserBlock.exists({
      $or: [
        { blockerId: userId, blockedId: targetUserId },
        { blockerId: targetUserId, blockedId: userId },
      ],
    });
    if (blocked) throw notFound();

    const discoverable =
      target.verificationStatus === 'APPROVED' &&
      target.showInDiscovery !== false &&
      target.isIncognitoMode !== true &&
      !checkDealbreakers(me, target as any).blocked;
    if (!discoverable && !(await hasMutualLike(userId, targetUserId))) throw notFound();
    return target;
  }

  async getUserSessions(userId: string) {
    const sessions = await AzuraSession.find({ userId })
      .sort({ updatedAt: -1 })
      .populate('targetProfileId', 'fullName photos prayerFrequency practicingLevel')
      .lean();
    return sessions.map((s) => this.hideSystemMessages(s));
  }

  async getSessionHistory(userId: string, sessionId: string) {
    if (!mongoose.Types.ObjectId.isValid(sessionId)) throw new NotFoundError('Conversation not found');
    const session = await AzuraSession.findOne({ _id: sessionId, userId })
      .populate('targetProfileId', 'fullName photos prayerFrequency practicingLevel')
      .lean();
    if (!session) throw new NotFoundError('Conversation not found');
    return this.hideSystemMessages(session);
  }

  /** Older conversations stored the internal prompt as a message; never return it. */
  private hideSystemMessages<T extends { messages: Array<{ role: string }> }>(session: T): T {
    return { ...session, messages: session.messages.filter((m) => m.role !== 'system') };
  }

  async clearSession(userId: string, sessionId: string) {
    if (!mongoose.Types.ObjectId.isValid(sessionId)) throw new NotFoundError('Conversation not found');
    return AzuraSession.findOneAndDelete({ _id: sessionId, userId });
  }

  private async callGemini(
    systemText: string,
    history: Array<{ role: string; content: string }>,
  ): Promise<{ reply: string; actionSuggestions: string[] }> {
    if (!env.GEMINI_API_KEY) throw new Error('GEMINI_API_KEY not set');

    // Gemini requires the conversation to start with a user turn
    const trimmed = [...history];
    while (trimmed.length && trimmed[0].role !== 'user') trimmed.shift();

    const body = JSON.stringify({
      systemInstruction: { parts: [{ text: systemText }] },
      contents: trimmed.map((m) => ({
        role: m.role === 'assistant' ? 'model' : 'user',
        parts: [{ text: m.content }],
      })),
      generationConfig: {
        temperature: 0.7,
        maxOutputTokens: 4096,
        responseMimeType: 'application/json',
        responseSchema: {
          type: 'OBJECT',
          properties: {
            reply: { type: 'STRING' },
            actionSuggestions: { type: 'ARRAY', items: { type: 'STRING' } },
          },
          required: ['reply', 'actionSuggestions'],
        },
      },
    });

    // Primary model first, then a backup; one quick retry on overload/rate-limit
    const models = [env.GEMINI_MODEL, 'gemini-3-flash-preview', 'gemini-3.5-flash'].filter((m, i, a) => a.indexOf(m) === i);
    let res: Response | undefined;
    let lastErr = '';
    outer: for (const model of models) {
      for (let attempt = 0; attempt < 2; attempt++) {
        res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'x-goog-api-key': env.GEMINI_API_KEY },
          signal: AbortSignal.timeout(12000),
          body,
        });
        if (res.ok) break outer;
        lastErr = `Gemini ${model} HTTP ${res.status}: ${(await res.text()).slice(0, 150)}`;
        if (res.status !== 503 && res.status !== 429) break; // not transient: try next model
        await new Promise((r) => setTimeout(r, 800));
      }
    }
    if (!res || !res.ok) throw new Error(lastErr);

    const data: any = await res.json();
    const text = data?.candidates?.[0]?.content?.parts?.map((p: any) => p.text || '').join('');
    if (!text) throw new Error('Empty Gemini response');
    const parsed = JSON.parse(text);
    if (!parsed.reply) throw new Error('Malformed Gemini response');
    return {
      reply: String(parsed.reply),
      actionSuggestions: Array.isArray(parsed.actionSuggestions)
        ? parsed.actionSuggestions.map(String).slice(0, 4)
        : [],
    };
  }

  private async generateResponse(
    prompt: string,
    targetProfile: any,
  ): Promise<{ reply: string; actionSuggestions: string[] }> {
    const p = prompt.toLowerCase();

    // 1. Compatibility / Match Fit
    if (p.includes('analyze') || p.includes('compatibility') || p.includes('fit') || p.includes('match')) {
      if (targetProfile) {
        return {
          reply: `✨ **Compatibility Reflection with ${targetProfile.fullName}**\n\n` +
            `• **Deen**: Their profile says: *"${targetProfile.prayerFrequency || targetProfile.practicingLevel || 'Not stated'}"*.\n` +
            `• **Timeline**: *"${targetProfile.marriageTimeline || 'Not stated'}"*.\n` +
            `• **Living & Relocation**: *"${targetProfile.livingArrangement || 'Not stated'}"* and *"${targetProfile.relocationWillingness || 'Not stated'}"*.\n\n` +
            `Compare these with your own answers before drawing conclusions.\n\n` +
            `**Azura's Neutral Recommendation:**\n` +
            `Schedule a structured discussion around the 8 Premarital Pillars in Stage 4 to evaluate mutual conflict resolution styles and long-term financial expectations.`,
          actionSuggestions: [
            `Suggest questions for ${targetProfile.fullName}`,
            'Stage 4 Roadmap topics',
            'How to involve Wali early?',
          ],
        };
      }
      return {
        reply: `✨ **Halal Match Compatibility Analysis**\n\n` +
          `When seeking a life partner in Islam, the Prophet (ﷺ) instructed us to prioritize **Deen and good character**.\n\n` +
          `Key alignment pillars to evaluate:\n` +
          `1. **Core Deen**: Consistency in daily Fardh Salah, Halal earnings, and Quranic reflection.\n` +
          `2. **Life Visions**: Expectations around in-laws, living arrangements, and children's upbringing.\n` +
          `3. **Communication**: Mutual gentleness (*rifq*) and ability to resolve disagreements with adab.\n\n` +
          `Select any profile to analyze specific compatibility!`,
        actionSuggestions: [
          'Analyze Match Fit',
          'Premarital financial questions',
          'Involving the Wali',
        ],
      };
    }

    // 2. Icebreakers & Respectful Conversation Starters
    if (p.includes('icebreaker') || p.includes('starter') || p.includes('first chat') || p.includes('how to start')) {
      return {
        reply: `🌱 **3 Respectful Conversation Starters with High Islamic Adab:**\n\n` +
          `1. *"Assalamu Alaikum! I noticed your commitment to daily prayer and family in your profile. What spiritual routines bring you the most peace during a busy week?"*\n\n` +
          `2. *"Assalamu Alaikum! May I ask what core virtues and values you are most keen to build a marital home upon?"*\n\n` +
          `3. *"Assalamu Alaikum! I found your perspective on relocation and career very thoughtful. How do you see those balancing after marriage?"*\n\n` +
          `These prompts are gentle, purpose-driven, and protect the modesty (*haya*) of both sides.`,
        actionSuggestions: [
          'Ask about Stage 4 Deen questions',
          'Finances & Mahr discussion tips',
          'How to involve Wali?',
        ],
      };
    }

    // 3. Wali / Family Involvement
    if (p.includes('wali') || p.includes('father') || p.includes('family') || p.includes('parents')) {
      return {
        reply: `🤝 **Involving the Wali with Grace and Confidence:**\n\n` +
          `In Islamic tradition, the Wali protects and honors the bride. Involving family early brings Barakah and transparency:\n\n` +
          `• **For Brothers**: Frame it with respect: *"I want to ensure this connection is blessed and honorable to your family. Whenever you feel comfortable, I would be honored to speak with your Wali."*\n\n` +
          `• **For Sisters**: Set your boundary warmly: *"My family and Wali are deeply supportive of my marriage journey. I prefer that they are involved early to keep everything blessed."*\n\n` +
          `In HalalSwipe, you can schedule a supervised 3-party call in the **Barakah Room** (Stage 6 of the Roadmap)!`,
        actionSuggestions: [
          'Barakah Room schedule guide',
          'Dealbreakers discussion tips',
          'Pre-marital checklist',
        ],
      };
    }

    // 4. Mahr & Finances
    if (p.includes('mahr') || p.includes('dowry') || p.includes('finance') || p.includes('money') || p.includes('budget')) {
      return {
        reply: `💰 **Islamic Perspective on Mahr & Financial Responsibilities:**\n\n` +
          `• **Mahr**: In Islam, Mahr is an obligatory gift of honor given by the groom to the bride. The Prophet (ﷺ) encouraged moderation: *"The most blessed marriage is the one with the least financial burden"* (Ahmad).\n` +
          `• **Financial Transparency**: Discuss savings habits, budgeting for a home, and financial boundaries openly in Stage 4.\n` +
          `• **Maintenance (Nafaqah)**: In Islam, the husband bears the primary responsibility for basic housing, food, and clothing, while mutual cooperation brings peace.`,
        actionSuggestions: [
          'Premarital financial questions',
          'Stage 4 Roadmap Pillars',
          'Wali discussion advice',
        ],
      };
    }

    // 5. Default Empathetic Islamic Guidance
    return {
      reply: `💡 **Azura's Premarital Reflection:**\n\n` +
        `Assalamu Alaikum wa Rahmatullah. An honorable marriage is built on mutual mercy (*Mawaddah wa Rahmah*), realistic expectations, and clear boundaries.\n\n` +
        `• Take things one step at a time without feeling pressured.\n` +
        `• Pray Salat al-Istikhara whenever weighing major feelings or decisions.\n` +
        `• Do not hesitate to discuss potential dealbreakers openly before emotional attachment develops.\n\n` +
        `What specific topic would you like us to explore together?`,
      actionSuggestions: [
        'Analyze Match Fit',
        'Respectful Icebreakers',
        'Involving the Wali',
        '8 Premarital Pillars',
      ],
    };
  }
}

