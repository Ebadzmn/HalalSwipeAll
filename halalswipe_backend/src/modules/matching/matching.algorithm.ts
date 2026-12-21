import { IProfile } from '../../database/models';

export interface CompatibilityReason {
  key: string;
  label: string;
  points: number;
  max: number;
  status: 'strong' | 'partial' | 'low';
  note: string;
}

export interface CompatibilityResult {
  score: number;
  reasons: CompatibilityReason[];
}

export class MatchingAlgorithm {
  /**
   * Explainable compatibility: every factor reports how many points it earned out of its
   * maximum, plus a short human note. Factors with missing data are left out and the
   * remaining ones are re-scaled to 100, so thin profiles are not punished or inflated.
   */
  static explainCompatibility(user: IProfile, candidate: IProfile, distanceKm?: number): CompatibilityResult {
    const factors: CompatibilityReason[] = [];
    const add = (key: string, label: string, max: number, earned: number, note: string) => {
      const ratio = earned / max;
      factors.push({
        key,
        label,
        points: Math.round(earned * 10) / 10,
        max,
        status: ratio >= 0.75 ? 'strong' : ratio >= 0.4 ? 'partial' : 'low',
        note,
      });
    };

    // 1. Deen & prayer (25)
    const rank = (p: Partial<IProfile>): number | null => {
      const t = `${p.prayerFrequency || ''} ${p.practicingLevel || ''}`.toLowerCase();
      if (!t.trim()) return null;
      if (/always|5 times|always_praying/.test(t)) return 3;
      if (/usually|most prayers|usually_praying/.test(t)) return 2;
      if (/sometimes|weekend|sometimes_praying/.test(t)) return 1;
      if (/learning|striving|revert/.test(t)) return 0;
      return null;
    };
    const ur = rank(user);
    const cr = rank(candidate);
    if (ur !== null && cr !== null) {
      const diff = Math.abs(ur - cr);
      const earned = diff === 0 ? 25 : diff === 1 ? 16 : diff === 2 ? 7 : 0;
      add('deen', 'Deen & prayer', 25, earned, diff === 0 ? 'You share the same prayer commitment' : diff === 1 ? 'Close prayer habits' : 'Different prayer habits to discuss');
    }

    // 2. Marriage timeline (15)
    const months = (t?: string): number | null => {
      const s = (t || '').toLowerCase();
      if (!s) return null;
      if (/asap|1\s*-\s*3/.test(s)) return 2;
      if (/6 months/.test(s)) return 6;
      if (/within 1 year|1 year/.test(s)) return 12;
      if (/1\s*-\s*2/.test(s)) return 18;
      return 24; // flexible
    };
    const ut = months(user.marriageTimeline);
    const ct = months(candidate.marriageTimeline);
    if (ut !== null && ct !== null) {
      const gap = Math.abs(ut - ct);
      const earned = gap <= 3 ? 15 : gap <= 7 ? 11 : gap <= 13 ? 6 : 2;
      add('timeline', 'Marriage timeline', 15, earned, gap <= 3 ? 'Both ready on a similar timeline' : gap <= 7 ? 'Timelines are fairly close' : 'Timelines differ - worth discussing early');
    }

    // 3. Lifestyle: halal diet, smoking, modesty (15)
    {
      let earned = 0;
      let max = 0;
      const notes: string[] = [];
      if (user.eatsHalalStrictly !== undefined && candidate.eatsHalalStrictly !== undefined) {
        max += 6;
        if (user.eatsHalalStrictly === candidate.eatsHalalStrictly) { earned += 6; notes.push('same halal diet standard'); }
      }
      if (user.smokesOrDrinks !== undefined && candidate.smokesOrDrinks !== undefined) {
        max += 5;
        if (user.smokesOrDrinks === candidate.smokesOrDrinks) { earned += 5; notes.push('same smoking lifestyle'); }
      }
      if (user.hasHijabOrBeard !== undefined && candidate.hasHijabOrBeard !== undefined) {
        max += 4;
        if (user.hasHijabOrBeard === candidate.hasHijabOrBeard) { earned += 4; notes.push('similar modesty practice'); }
      }
      if (max > 0) {
        add('lifestyle', 'Lifestyle & values', 15, (earned / max) * 15, notes.length ? `Aligned on: ${notes.join(', ')}` : 'Different lifestyle choices');
      }
    }

    // 4. Family & living arrangement (10)
    {
      const a = (user.livingArrangement || '').toLowerCase();
      const b = (candidate.livingArrangement || '').toLowerCase();
      if (a && b) {
        const fam = (s: string) => /family|parent|in-?law/.test(s);
        const ind = (s: string) => /independent|own home/.test(s);
        const flex = (s: string) => /flexible|shared/.test(s);
        let earned = 4;
        let note = 'Living preferences differ';
        if (a === b || (fam(a) && fam(b)) || (ind(a) && ind(b))) { earned = 10; note = 'Same living arrangement preference'; }
        else if (flex(a) || flex(b)) { earned = 7; note = 'One of you is flexible on living arrangement'; }
        else if ((fam(a) && ind(b)) || (ind(a) && fam(b))) { earned = 2; note = 'Family vs independent living - discuss early'; }
        add('family', 'Family & living', 10, earned, note);
      }
    }

    // 5. Location & relocation (20)
    {
      const userReloc = (user.relocationWillingness || '').toLowerCase();
      const candReloc = (candidate.relocationWillingness || '').toLowerCase();
      const open = (r: string) => /anywhere|international|open|dependent|within_country/.test(r);
      let earned: number | null = null;
      let note = '';
      if (distanceKm !== undefined && !isNaN(distanceKm)) {
        if (distanceKm <= 25) { earned = 20; note = 'Live in the same city / area'; }
        else if (distanceKm <= 75) { earned = 16; note = 'Within easy commute distance'; }
        else if (distanceKm <= 250) { earned = 11; note = 'Same region'; }
        else if (open(userReloc) && open(candReloc)) { earned = 12; note = 'Far apart, but both open to relocating'; }
        else if (/not_willing|prefer staying/.test(userReloc + candReloc)) { earned = 2; note = 'Far apart and relocation is a concern'; }
        else { earned = 6; note = 'Long distance'; }
      } else {
        const uc = (user.city || '').trim().toLowerCase();
        const cc = (candidate.city || '').trim().toLowerCase();
        const uco = (user.country || '').trim().toLowerCase();
        const cco = (candidate.country || '').trim().toLowerCase();
        if (uc && cc && uc !== 'not set' && (uc === cc || uc.includes(cc) || cc.includes(uc))) { earned = 18; note = 'Live in the same city'; }
        else if (uco && cco && uco !== 'not set' && uco === cco) { earned = 12; note = 'Live in the same country'; }
        else if (open(userReloc) && open(candReloc)) { earned = 10; note = 'Both open to relocating'; }
      }
      if (earned !== null) add('location', 'Location & relocation', 20, earned, note);
    }

    // 6. Age & height preferences, both directions (10)
    {
      const age = (dob?: Date) => (dob ? Math.floor((Date.now() - new Date(dob).getTime()) / (365.25 * 24 * 3600 * 1000)) : null);
      const ua = age(user.dateOfBirth);
      const ca = age(candidate.dateOfBirth);
      let earned = 0;
      let max = 0;
      const notes: string[] = [];
      if (ca !== null && user.ageRangePreference) {
        max += 5;
        if (ca >= user.ageRangePreference.min && ca <= user.ageRangePreference.max) { earned += 5; notes.push('their age fits your range'); }
      }
      if (ua !== null && candidate.ageRangePreference) {
        max += 3;
        if (ua >= candidate.ageRangePreference.min && ua <= candidate.ageRangePreference.max) { earned += 3; notes.push('your age fits theirs'); }
      }
      if (candidate.heightCm && user.heightRangePreference) {
        max += 2;
        if (candidate.heightCm >= user.heightRangePreference.min && candidate.heightCm <= user.heightRangePreference.max) { earned += 2; notes.push('height fits your preference'); }
      }
      if (max > 0) add('preferences', 'Age & height preferences', 10, (earned / max) * 10, notes.length ? `Matches: ${notes.join(', ')}` : 'Outside your preferred range');
    }

    // 7. Shared interests (5)
    {
      const ui = (user.interests || []).map((i) => i.toLowerCase());
      const ci = (candidate.interests || []).map((i) => i.toLowerCase());
      if (ui.length && ci.length) {
        const shared = ui.filter((i) => ci.includes(i));
        const earned = Math.min(5, shared.length * 2.5);
        add('interests', 'Shared interests', 5, earned, shared.length ? `You both enjoy ${shared.slice(0, 3).join(', ')}` : 'No shared interests listed yet');
      }
    }

    const totalMax = factors.reduce((s, f) => s + f.max, 0);
    const totalEarned = factors.reduce((s, f) => s + f.points, 0);
    // Too little data to be meaningful -> neutral score rather than a misleading high/low one
    const score = totalMax < 30 ? 60 : Math.round((totalEarned / totalMax) * 100);

    return { score: Math.max(10, Math.min(100, score)), reasons: factors };
  }

  /** Backwards compatible number-only score. */
  static calculateCompatibility(user: IProfile, candidate: IProfile, distanceKm?: number): number {
    return this.explainCompatibility(user, candidate, distanceKm).score;
  }

  /**
   * Calculate distance between two coordinates in kilometers (Haversine formula)
   */
  static calculateHaversineDistanceKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // Earth's radius in kilometers
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos((lat1 * Math.PI) / 180) *
        Math.cos((lat2 * Math.PI) / 180) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }
}
