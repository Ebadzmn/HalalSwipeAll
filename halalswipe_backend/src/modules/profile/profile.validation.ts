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

export const submitVerificationSchema = z.object({
  body: z.object({
    nidNumber: z.string().optional(),
    nidFrontImage: z.string().optional(),
    nidBackImage: z.string().optional(),
    liveSelfieImage: z.string().optional(),
    waliName: z.string().optional(),
    waliRelationship: z.string().optional(),
    waliRelation: z.string().optional(),
    waliPhone: z.string().optional(),
    waliEmail: z.string().optional(),
  }),
});

export const verifyProfileSchema = z.object({
  body: z.object({
    isSelfieVerified: z.boolean().optional(),
    selfieImage: z.string().optional(),
    nidNumber: z.string().optional(),
    nidFrontImage: z.string().optional(),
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
  }),
});
