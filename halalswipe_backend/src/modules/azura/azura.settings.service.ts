import { AzuraSession, AzuraSettings, AzuraUsage } from '../../database/models';
import { env } from '../../config/env.config';
import { ErrorCodes } from '../../common/constants/error-codes';
import { ForbiddenError } from '../../common/errors/forbidden.error';
import { TooManyRequestsError } from '../../common/errors/too-many-requests.error';

/** Bump when the consent text changes materially; everyone is then asked again. */
export const AZURA_CONSENT_VERSION = 1;

export interface AzuraSettingsUpdate {
  consent?: boolean;
  shareMyProfile?: boolean;
  shareMatchProfile?: boolean;
}

const dateKey = () => new Date().toISOString().slice(0, 10);
const nextReset = () => new Date((Math.floor(Date.now() / 86400000) + 1) * 86400000);

export class AzuraSettingsService {
  async getSettings(userId: string) {
    const [settings, usage] = await Promise.all([
      AzuraSettings.findOne({ userId }).lean(),
      AzuraUsage.findOne({ userId, dateKey: dateKey() }).lean(),
    ]);
    return {
      hasConsented: settings?.consentVersion === AZURA_CONSENT_VERSION,
      consentVersion: AZURA_CONSENT_VERSION,
      consentAt: settings?.consentAt ?? null,
      shareMyProfile: settings?.shareMyProfile ?? false,
      shareMatchProfile: settings?.shareMatchProfile ?? false,
      usage: this.usageView(usage?.count ?? 0),
    };
  }

  async updateSettings(userId: string, update: AzuraSettingsUpdate) {
    const set: Record<string, unknown> = {};
    const unset: Record<string, unknown> = {};
    if (update.shareMyProfile !== undefined) set.shareMyProfile = update.shareMyProfile;
    if (update.shareMatchProfile !== undefined) set.shareMatchProfile = update.shareMatchProfile;
    if (update.consent === true) {
      set.consentVersion = AZURA_CONSENT_VERSION;
      set.consentAt = new Date();
    } else if (update.consent === false) {
      // Withdrawing consent also switches off all profile sharing.
      unset.consentVersion = 1;
      unset.consentAt = 1;
      set.shareMyProfile = false;
      set.shareMatchProfile = false;
    }
    await AzuraSettings.updateOne(
      { userId },
      { $set: set, ...(Object.keys(unset).length ? { $unset: unset } : {}) },
      { upsert: true },
    );
    return this.getSettings(userId);
  }

  /** Throws unless the user agreed to the current consent text. */
  async requireConsent(userId: string) {
    const settings = await AzuraSettings.findOne({ userId }).lean();
    if (settings?.consentVersion !== AZURA_CONSENT_VERSION) {
      throw new ForbiddenError('Please review and accept how Azura uses your data first', ErrorCodes.AZURA_CONSENT_REQUIRED);
    }
    return settings;
  }

  /** Atomically takes one message from today's allowance, or throws 429. */
  async reserveMessage(userId: string) {
    const key = dateKey();
    // Second attempt covers two first-of-the-day requests racing on the upsert.
    for (let attempt = 0; attempt < 2; attempt++) {
      try {
        const doc = await AzuraUsage.findOneAndUpdate(
          { userId, dateKey: key, count: { $lt: env.AZURA_DAILY_LIMIT } },
          { $inc: { count: 1 } },
          { upsert: true, new: true },
        );
        return { key, usage: this.usageView(doc!.count) };
      } catch (err) {
        if ((err as { code?: number }).code !== 11000) throw err;
      }
    }
    throw new TooManyRequestsError(
      `You have used all ${env.AZURA_DAILY_LIMIT} Azura messages for today`,
      ErrorCodes.AZURA_LIMIT_REACHED,
      this.usageView(env.AZURA_DAILY_LIMIT),
    );
  }

  /** Gives the message back when the AI could not answer. */
  async refundMessage(userId: string, key: string) {
    const doc = await AzuraUsage.findOneAndUpdate(
      { userId, dateKey: key, count: { $gt: 0 } },
      { $inc: { count: -1 } },
      { new: true },
    );
    return this.usageView(doc?.count ?? 0);
  }

  async deleteAllSessions(userId: string) {
    const res = await AzuraSession.deleteMany({ userId });
    return { deleted: res.deletedCount ?? 0 };
  }

  private usageView(used: number) {
    const limit = env.AZURA_DAILY_LIMIT;
    return { limit, used, remaining: Math.max(0, limit - used), resetsAt: nextReset().toISOString() };
  }
}
