import mongoose from 'mongoose';
import { AzuraSession, Profile } from '../../database/models';
import { AZURA_SYSTEM_PROMPT, AZURA_RULES } from './azura.prompts';
import { env } from '../../config/env.config';

export class AzuraService {
  /**
   * Main chat interface with Azura Islamic Pre-marital Advisor
   */
  async askAdvisor(
    userId: string,
    prompt: string,
    sessionId?: string,
    targetProfileId?: string,
    category = 'general',
  ) {
    let session = null;

    if (sessionId && mongoose.Types.ObjectId.isValid(sessionId)) {
      session = await AzuraSession.findOne({ _id: sessionId, userId });
    }

    // Context from profiles if targetProfileId is provided
    let profileContext = '';
    let targetProfile = null;
    if (targetProfileId && mongoose.Types.ObjectId.isValid(targetProfileId)) {
      const [myProfile, target] = await Promise.all([
        Profile.findOne({ userId }),
        Profile.findById(targetProfileId),
      ]);
      targetProfile = target;
      if (myProfile && target) {
        profileContext = `
[CURRENT USER PROFILE]
- Name: ${myProfile.fullName}
- Prayer Habit: ${myProfile.prayerFrequency || myProfile.practicingLevel || 'Regularly prays'}
- Marriage Timeline: ${myProfile.marriageTimeline || 'Within 6-12 months'}
- Relocation Preference: ${myProfile.relocationWillingness || 'Flexible'}
- Living Preference: ${myProfile.livingArrangement || 'Independent home'}

[TARGET MATCH PROFILE]
- Name: ${target.fullName}
- Prayer Habit: ${target.prayerFrequency || target.practicingLevel || 'Regularly prays'}
- Marriage Timeline: ${target.marriageTimeline || 'Within 6-12 months'}
- Relocation Preference: ${target.relocationWillingness || 'Open to discuss'}
- Living Preference: ${target.livingArrangement || 'Independent home'}
`;
      }
    }

    if (!session) {
      session = await AzuraSession.create({
        userId,
        targetProfileId: targetProfileId && mongoose.Types.ObjectId.isValid(targetProfileId) ? targetProfileId : undefined,
        category,
        messages: [
          { role: 'system', content: `${AZURA_SYSTEM_PROMPT}\n${AZURA_RULES}\n${profileContext}` },
          { role: 'user', content: prompt },
        ],
      });
    } else {
      session.messages.push({ role: 'user', content: prompt });
      await session.save();
    }

    // Generate intelligent advice
    const systemText =
      session.messages.find((m) => m.role === 'system')?.content ||
      `${AZURA_SYSTEM_PROMPT}\n${AZURA_RULES}\n${profileContext}`;
    const history = session.messages.filter((m) => m.role !== 'system').slice(-20);

    let result: { reply: string; actionSuggestions: string[] };
    try {
      result = await this.callGemini(systemText, history);
    } catch (err) {
      console.error('Azura Gemini error, using fallback:', (err as Error).message);
      result = await this.generateResponse(prompt, profileContext, targetProfile);
    }
    const { reply, actionSuggestions } = result;

    session.messages.push({
      role: 'assistant',
      content: reply,
      actionSuggestions,
    });
    await session.save();

    return {
      sessionId: session._id.toString(),
      response: reply,
      actionSuggestions,
      history: session.messages,
    };
  }

  async getUserSessions(userId: string) {
    return AzuraSession.find({ userId })
      .sort({ updatedAt: -1 })
      .populate('targetProfileId', 'fullName photos prayerFrequency practicingLevel');
  }

  async getSessionHistory(userId: string, sessionId: string) {
    return AzuraSession.findOne({ _id: sessionId, userId }).populate(
      'targetProfileId',
      'fullName photos prayerFrequency practicingLevel',
    );
  }

  async clearSession(userId: string, sessionId: string) {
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
    profileContext: string,
    targetProfile: any,
  ): Promise<{ reply: string; actionSuggestions: string[] }> {
    const p = prompt.toLowerCase();

    // 1. Compatibility / Match Fit
    if (p.includes('analyze') || p.includes('compatibility') || p.includes('fit') || p.includes('match')) {
      if (targetProfile) {
        return {
          reply: `✨ **Compatibility Reflection with ${targetProfile.fullName}**\n\n` +
            `• **Deen & Spiritual Alignment**: Both of you maintain dedication to daily Salah and Islamic values (${targetProfile.prayerFrequency || targetProfile.practicingLevel || 'Prays regularly'}). This forms a blessed foundation for Barakah in your home.\n` +
            `• **Timeline Readiness**: ${targetProfile.fullName}'s expected timeline is *"${targetProfile.marriageTimeline || 'Within 6-12 months'}"*. Aligning your personal readiness early prevents misunderstandings.\n` +
            `• **Living & Relocation**: Preferences indicate *"${targetProfile.livingArrangement || 'Independent accommodation'}"* and *"${targetProfile.relocationWillingness || 'Flexible'}"*.\n\n` +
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

