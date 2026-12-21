import { z } from 'zod';

export const updateBasicInfoSchema = z.object({
  body: z.object({
    fullName: z.string().min(2).optional(),
    gender: z.enum(['MALE', 'FEMALE', 'Brother', 'Sister']).optional(),
    birthDate: z.string().optional(),
    dateOfBirth: z.string().optional(),
    heightCm: z.number().optional(),
    education: z.string().optional(),
    educationLevel: z.string().optional(),
    profession: z.string().optional(),
    maritalStatus: z.string().optional(),
    location: z.string().optional(),
    city: z.string().optional(),
    country: z.string().optional(),
    latitude: z.number().optional(),
    longitude: z.number().optional(),
    photos: z.array(z.string()).optional(),
    isPhotoBlurred: z.boolean().optional(),
    blurredPhotos: z.boolean().optional(),
  }),
});

export const updateLifestyleSchema = z.object({
  body: z.object({
    livingArrangement: z.string().optional(),
    languages: z.array(z.string()).optional(),
    interests: z.array(z.string()).optional(),
    dietPreference: z.string().optional(),
    eatsHalalStrictly: z.boolean().optional(),
    smokePreference: z.string().optional(),
    smokesOrDrinks: z.boolean().optional(),
  }),
});

export const updateDeenSchema = z.object({
  body: z.object({
    prayerFrequency: z.string().optional(),
    fastingPractice: z.string().optional(),
    modestyPractice: z.string().optional(),
    quranHabit: z.string().optional(),
    religiousPracticeLevel: z.string().optional(),
    practicingLevel: z.string().optional(),
    sect: z.string().optional(),
    hasHijabOrBeard: z.boolean().optional(),
  }),
});

export const updateIntentionsSchema = z.object({
  body: z.object({
    marriageTimeline: z.string().optional(),
    ageRangePreference: z
      .object({
        min: z.number(),
        max: z.number(),
      })
      .optional(),
    heightRangePreference: z
      .object({
        min: z.number(),
        max: z.number(),
      })
      .optional(),
    relocationWillingness: z.string().optional(),
    waliInvolvement: z.string().optional(),
    intentions: z.array(z.string()).optional(),
  }),
});

export const updateDealbreakersSchema = z.object({
  body: z.object({
    dealbreakers: z.array(z.string()).optional(),
    activeDealbreakers: z.array(z.string()).optional(),
  }),
});

const DUMMY_ID_WORDS = ['TEST', 'FAKE', 'DUMMY', 'SAMPLE', 'NONE', 'NULL', 'ADMIN', 'QWERTY', 'ASDF'];

export function validateIdDocumentNumber(
  raw: string,
  docType: 'DRIVERS_LICENSE' | 'PASSPORT' | 'STATE_ID' = 'DRIVERS_LICENSE',
): { valid: boolean; message?: string } {
  const normalized = raw.trim().toUpperCase();
  if (!normalized) {
    return { valid: false, message: 'Please enter your government-issued ID number.' };
  }

  const compact = normalized.replace(/[\s-]/g, '');

  if (docType === 'PASSPORT') {
    if (!/^[A-Z0-9]{6,9}$/.test(compact)) {
      return {
        valid: false,
        message: 'Passport number must be 6 to 9 letters and numbers (e.g., A12345678).',
      };
    }
  } else {
    if (!/^[A-Z0-9-]{6,16}$/.test(normalized) || compact.length < 6 || compact.length > 16) {
      return {
        valid: false,
        message:
          docType === 'STATE_ID'
            ? 'State ID number must be 6 to 16 alphanumeric characters.'
            : "Driver's license number must be 6 to 16 alphanumeric characters (e.g., D1234567).",
      };
    }
  }

  if (!/\d/.test(compact)) {
    return { valid: false, message: 'ID number must include at least one digit.' };
  }

  // Block repeated identical characters (e.g., 333333, 00000000)
  if (/^(.)\1+$/.test(compact)) {
    return { valid: false, message: 'Please enter a valid ID number (repeated digits are not allowed).' };
  }

  // Block low-entropy junk (e.g., 121212, 112211, 3333)
  if (new Set(compact.split('')).size < 3) {
    return { valid: false, message: 'Please enter a valid government-issued ID number.' };
  }

  // Block obvious sequential patterns (e.g., 123456, 987654, ABCDEF)
  const sequences = ['0123456789', '9876543210', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'ZYXWVUTSRQPONMLKJIHGFEDCBA'];
  if (sequences.some((seq) => seq.includes(compact))) {
    return { valid: false, message: 'Sequential placeholder numbers are not accepted.' };
  }

  // Block dummy test words
  if (DUMMY_ID_WORDS.some((word) => compact.includes(word))) {
    return { valid: false, message: 'Placeholder or test ID numbers are not accepted.' };
  }

  return { valid: true };
}

export const submitVerificationSchema = z.object({
  body: z
    .object({
      idDocumentType: z.enum(['DRIVERS_LICENSE', 'PASSPORT', 'STATE_ID']).optional(),
      idIssuingCountry: z.string().max(64).optional(),
      idNumber: z.string().optional(),
      nidNumber: z.string().optional(),
      idFrontImage: z.string().optional(),
      nidFrontImage: z.string().optional(),
      idBackImage: z.string().optional(),
      nidBackImage: z.string().optional(),
      liveSelfieImage: z.string().optional(),
      waliName: z.string().optional(),
      waliRelationship: z.string().optional(),
      waliRelation: z.string().optional(),
      waliPhone: z.string().optional(),
      waliEmail: z.string().optional(),
    })
    .superRefine((body, ctx) => {
      const rawId = (body.idNumber || body.nidNumber || '').trim();
      const docType = body.idDocumentType || 'DRIVERS_LICENSE';
      const check = validateIdDocumentNumber(rawId, docType);
      if (!check.valid) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['idNumber'],
          message: check.message || 'Invalid ID number.',
        });
      }
    }),
});

export const verifyProfileSchema = z.object({
  body: z.object({
    isSelfieVerified: z.boolean().optional(),
    selfieImage: z.string().optional(),
    idDocumentType: z.enum(['DRIVERS_LICENSE', 'PASSPORT', 'STATE_ID']).optional(),
    idIssuingCountry: z.string().max(64).optional(),
    idNumber: z.string().optional(),
    nidNumber: z.string().optional(),
    idFrontImage: z.string().optional(),
    nidFrontImage: z.string().optional(),
    idBackImage: z.string().optional(),
    nidBackImage: z.string().optional(),
    liveSelfieImage: z.string().optional(),
    waliName: z.string().optional(),
    waliRelationship: z.string().optional(),
    waliRelation: z.string().optional(),
    waliPhone: z.string().optional(),
    waliEmail: z.string().optional(),
  }),
});

export const updateProfileWizardSchema = z.object({
  body: z.object({
    step: z.number().int().min(1).max(6).optional(),
    // Step 1
    fullName: z.string().optional(),
    gender: z.enum(['MALE', 'FEMALE', 'Brother', 'Sister']).optional(),
    dateOfBirth: z.string().optional(),
    birthDate: z.string().optional(),
    heightCm: z.number().optional(),
    city: z.string().optional(),
    country: z.string().optional(),
    location: z.string().optional(),
    latitude: z.number().optional(),
    longitude: z.number().optional(),

    // Step 2
    sect: z.string().optional(),
    practicingLevel: z.string().optional(),
    prayerFrequency: z.string().optional(),
    fastingPractice: z.string().optional(),
    modestyPractice: z.string().optional(),
    quranHabit: z.string().optional(),
    religiousPracticeLevel: z.string().optional(),
    eatsHalalStrictly: z.boolean().optional(),
    smokesOrDrinks: z.boolean().optional(),
    smokePreference: z.string().optional(),
    dietPreference: z.string().optional(),
    hasHijabOrBeard: z.boolean().optional(),

    // Step 3
    livingArrangement: z.string().optional(),
    languages: z.array(z.string()).optional(),
    interests: z.array(z.string()).optional(),
    educationLevel: z.string().optional(),
    education: z.string().optional(),
    profession: z.string().optional(),
    incomeRange: z.string().optional(),

    // Step 4
    marriageTimeline: z.string().optional(),
    ageRangePreference: z
      .object({
        min: z.number(),
        max: z.number(),
      })
      .optional(),
    heightRangePreference: z
      .object({
        min: z.number(),
        max: z.number(),
      })
      .optional(),
    relocationWillingness: z.string().optional(),
    waliInvolvement: z.string().optional(),
    maritalStatus: z.string().optional(),
    hasChildren: z.boolean().optional(),
    wantsChildren: z.boolean().optional(),

    // Step 5: Wali
    waliName: z.string().optional(),
    waliPhone: z.string().optional(),
    waliEmail: z.string().optional(),
    waliRelationship: z.string().optional(),
    waliRelation: z.string().optional(),

    bio: z.string().optional(),
    photos: z.array(z.string()).optional(),
    blurredPhotos: z.boolean().optional(),
    isPhotoBlurred: z.boolean().optional(),
    dealbreakers: z.array(z.string()).optional(),
  }),
});

export const updatePrivacySchema = z.object({
  body: z.object({
    isWaliSupervisionActive: z.boolean().optional(),
    blurredPhotos: z.boolean().optional(),
    isPhotoBlurred: z.boolean().optional(),
    isIncognitoMode: z.boolean().optional(),
    showInDiscovery: z.boolean().optional(),
    showLastActive: z.boolean().optional(),
  }),
});
