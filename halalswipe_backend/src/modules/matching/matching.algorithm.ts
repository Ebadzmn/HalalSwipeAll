import { IProfile } from '../../database/models';

export class MatchingAlgorithm {
  /**
   * Calculates compatibility score (0-100%) between two profiles based on Islamic values,
   * lifestyle, practicing level, dealbreakers, location proximity, and relocation preferences.
   */
  static calculateCompatibility(user: IProfile, candidate: IProfile, distanceKm?: number): number {
    let score = 50; // Baseline score

    // 1. Practicing Level Match (up to 30 points)
    if (user.practicingLevel && candidate.practicingLevel) {
      if (user.practicingLevel === candidate.practicingLevel) {
        score += 30;
      } else {
        score += 10;
      }
    }

    // 2. Halal Food Strictness (10 points)
    if (user.eatsHalalStrictly === candidate.eatsHalalStrictly) {
      score += 10;
    }

    // 3. Modesty / Hijab / Beard alignment (10 points)
    if (user.hasHijabOrBeard === candidate.hasHijabOrBeard) {
      score += 10;
    }

    // 4. Dealbreaker checks (heavy penalty if violated)
    if (candidate.smokesOrDrinks && user.dealbreakers?.includes('NON_SMOKER')) {
      score -= 40;
    }

    if (candidate.hasChildren && user.dealbreakers?.includes('NO_CHILDREN')) {
      score -= 30;
    }

    // 5. Geographical proximity & Relocation Willingness (up to 20 points)
    if (distanceKm !== undefined && !isNaN(distanceKm)) {
      if (distanceKm <= 25) {
        score += 20; // Very close (same city / metro area)
      } else if (distanceKm <= 75) {
        score += 15; // Nearby district / commute distance
      } else if (distanceKm <= 250) {
        score += 10; // Same state / region
      } else {
        // Long distance / International
        const userReloc = user.relocationWillingness || 'WITHIN_COUNTRY';
        const candReloc = candidate.relocationWillingness || 'WITHIN_COUNTRY';

        if (userReloc === 'INTERNATIONAL' && candReloc === 'INTERNATIONAL') {
          score += 15; // Both genuinely eager to relocate globally for Nikah
        } else if (userReloc === 'NOT_WILLING' || candReloc === 'NOT_WILLING') {
          score -= 15; // Incompatible distance preference
        } else {
          score += 5;
        }
      }
    } else {
      // Fallback if coordinates are absent: use text matching
      const userCity = (user.city || '').trim().toLowerCase();
      const candCity = (candidate.city || '').trim().toLowerCase();
      const userCountry = (user.country || '').trim().toLowerCase();
      const candCountry = (candidate.country || '').trim().toLowerCase();

      if (userCity && candCity && (userCity === candCity || userCity.includes(candCity) || candCity.includes(userCity))) {
        score += 18;
      } else if (userCountry && candCountry && userCountry === candCountry) {
        score += 10;
      } else {
        if (user.relocationWillingness === 'INTERNATIONAL' && candidate.relocationWillingness === 'INTERNATIONAL') {
          score += 12;
        }
      }
    }

    return Math.max(10, Math.min(100, score));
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
