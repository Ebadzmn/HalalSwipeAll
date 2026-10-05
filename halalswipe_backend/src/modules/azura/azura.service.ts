import { AzuraSession } from '../../database/models';
import { AZURA_SYSTEM_PROMPT } from './azura.prompts';

export class AzuraService {
  async askAdvisor(userId: string, prompt: string, sessionId?: string) {
    let session = null;

    if (sessionId) {
      session = await AzuraSession.findOne({ _id: sessionId, userId });
    }

    if (!session) {
      session = await AzuraSession.create({
        userId,
        messages: [
          { role: 'system', content: AZURA_SYSTEM_PROMPT },
          { role: 'user', content: prompt },
        ],
      });
    } else {
      session.messages.push({ role: 'user', content: prompt });
      await session.save();
    }

    // AI advisor response generation
    const reply = this.generateIslamicPremaritalAdvice(prompt);

    session.messages.push({ role: 'assistant', content: reply });
    await session.save();

    return {
      sessionId: session._id,
      response: reply,
      history: session.messages,
    };
  }

  async getSessionHistory(userId: string, sessionId: string) {
    return AzuraSession.findOne({ _id: sessionId, userId });
  }

  private generateIslamicPremaritalAdvice(prompt: string): string {
    const p = prompt.toLowerCase();
    if (p.includes('mahr') || p.includes('dowry')) {
      return 'Bismillah. In Islam, Mahr is an obligatory gift of honor given by the groom to the bride. The Prophet (peace be upon him) encouraged moderation: "The most blessed marriage is the one with the least financial burden" (Ahmad). Discuss expectations openly, fairly, and kindly with sincerity.';
    }
    if (p.includes('wali') || p.includes('father') || p.includes('parents')) {
      return 'In Islamic tradition, the Wali protects and advises the bride. Involving family early brings Barakah and transparency into the process. We suggest arranging a gentle, structured introduction via our Barakah Room meeting.';
    }
    if (p.includes('dealbreaker') || p.includes('habit') || p.includes('conflict')) {
      return 'Clarity before Nikah prevents sorrow after Nikah. In Stage 4, ask about lifestyle, daily prayers, handling anger, financial duties, and family boundaries with mutual adab.';
    }
    return `Assalamu Alaikum wa Rahmatullah. Thank you for seeking guidance on this blessed journey of Nikah. Reflect on mutual piety, emotional readiness, and commitment to the Sunnah. How can I assist you further with your roadmap or questions?`;
  }
}
