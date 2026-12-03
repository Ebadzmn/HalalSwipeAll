export function calculateAge(dateOfBirth?: Date | string | null): number | null {
  if (!dateOfBirth) return null;
  const dob = dateOfBirth instanceof Date ? dateOfBirth : new Date(dateOfBirth);
  if (Number.isNaN(dob.getTime())) return null;

  const now = new Date();
  let age = now.getFullYear() - dob.getFullYear();
  const monthDiff = now.getMonth() - dob.getMonth();
  if (monthDiff < 0 || (monthDiff === 0 && now.getDate() < dob.getDate())) {
    age--;
  }
  return age > 0 && age < 120 ? age : null;
}

const isSet = (val?: string | null): val is string =>
  typeof val === 'string' && val.trim().length > 0 && val.trim().toLowerCase() !== 'not set';

export function resolveLocationFields(input: {
  location?: string;
  city?: string;
  country?: string;
}): { location?: string; city?: string; country?: string } {
  const result: { location?: string; city?: string; country?: string } = {};

  if (isSet(input.location)) {
    const raw = input.location.trim();
    result.location = raw;
    const parts = raw
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    if (!isSet(input.city) && parts.length >= 1) {
      result.city = parts[0];
    }
    if (!isSet(input.country) && parts.length >= 2) {
      result.country = parts.slice(1).join(', ');
    }
  }

  if (isSet(input.city)) {
    result.city = input.city.trim();
  }
  if (isSet(input.country)) {
    result.country = input.country.trim();
  }

  if (!result.location && result.city) {
    result.location = result.country ? `${result.city}, ${result.country}` : result.city;
  }

  return result;
}

export function formatProfileLocation(profile?: {
  city?: string;
  country?: string;
  location?: string;
} | null): string {
  if (!profile) return '';
  if (isSet(profile.city)) {
    return isSet(profile.country)
      ? `${profile.city.trim()}, ${profile.country.trim()}`
      : profile.city.trim();
  }
  if (isSet(profile.location)) {
    return profile.location.trim();
  }
  return '';
}

const isRemoteOrUploadUrl = (val?: string | null): val is string => {
  if (typeof val !== 'string') return false;
  const trimmed = val.trim();
  return (
    trimmed.startsWith('http://') ||
    trimmed.startsWith('https://') ||
    trimmed.startsWith('/uploads/')
  );
};

/**
 * Strips dead local device file paths (e.g. /data/user/0/..., /private/var/mobile/...)
 * and falls back to the user's uploaded liveSelfieImage when no uploaded profile photo exists.
 */
export function resolveDisplayPhotos(
  photos?: string[] | null,
  liveSelfieImage?: string | null,
): string[] {
  const validPhotos = Array.isArray(photos)
    ? photos.map((p) => (typeof p === 'string' ? p.trim() : '')).filter(isRemoteOrUploadUrl)
    : [];

  if (validPhotos.length > 0) {
    return validPhotos;
  }

  if (isRemoteOrUploadUrl(liveSelfieImage)) {
    return [liveSelfieImage.trim()];
  }

  return [];
}
