import mongoose, { Document, Schema, Model } from 'mongoose';

export type Role = 'USER' | 'WALI' | 'MODERATOR' | 'ADMIN';
export type Gender = 'MALE' | 'FEMALE';
export type PracticingLevel = 'ALWAYS_PRAYING' | 'USUALLY_PRAYING' | 'SOMETIMES_PRAYING' | 'REVERT_LEARNING';
export type SwipeAction = 'PASS' | 'LIKE' | 'SUPERLIKE';
export type MatchStatus = 'ACTIVE' | 'UNMATCHED' | 'STAGE_COMPLETED';
export type RoadmapStage =
  | 'STAGE_1_INTRO'
  | 'STAGE_2_VALUES'
  | 'STAGE_3_LIFESTYLE'
  | 'STAGE_4_DEEP_TOPICS'
  | 'STAGE_5_WALI_INVOLVEMENT'
  | 'STAGE_6_FAMILY_MEETING'
  | 'STAGE_7_FINAL_COMMITMENT';

// ================= USER MODEL =================
export interface IUser extends Document {
  email: string;
  phoneNumber?: string;
  passwordHash: string;
  role: Role;
  isVerified: boolean;
  isPhoneVerified: boolean;
  otpSecret?: string;
  otpExpiresAt?: Date;
  resetOtpHash?: string;
  resetOtpExpiresAt?: Date;
  resetOtpAttempts?: number;
  resetOtpSentAt?: Date;
  lastActiveAt?: Date;
  lastPushReminderAt?: Date;
  lastEmailReminderAt?: Date;
  refreshToken?: string;
  deviceTokens: string[];
  createdAt: Date;
  updatedAt: Date;
}

const UserSchema = new Schema<IUser>(
  {
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    phoneNumber: { type: String, unique: true, sparse: true },
    passwordHash: { type: String, required: true },
    role: { type: String, enum: ['USER', 'WALI', 'MODERATOR', 'ADMIN'], default: 'USER' },
    isVerified: { type: Boolean, default: false },
    isPhoneVerified: { type: Boolean, default: false },
    otpSecret: { type: String },
    otpExpiresAt: { type: Date },
    resetOtpHash: { type: String, select: false },
    resetOtpExpiresAt: { type: Date },
    resetOtpAttempts: { type: Number, default: 0 },
    resetOtpSentAt: { type: Date },
    lastActiveAt: { type: Date, index: true },
    lastPushReminderAt: { type: Date },
    lastEmailReminderAt: { type: Date },
    refreshToken: { type: String },
    deviceTokens: { type: [String], default: [] },
  },
  { timestamps: true },
);

export type VerificationStatus = 'UNVERIFIED' | 'PENDING_REVIEW' | 'APPROVED' | 'REJECTED';

export interface IProfile extends Document {
  userId: mongoose.Types.ObjectId;
  fullName: string;
  gender: Gender;
  dateOfBirth: Date;
  heightCm?: number;
  city: string;
  country: string;
  location?: string;
  latitude?: number;
  longitude?: number;
  locationGeo?: {
    type: 'Point';
    coordinates: [number, number];
  };

  sect: string;
  practicingLevel: PracticingLevel | string;
  prayerFrequency?: string;
  fastingPractice?: string;
  modestyPractice?: string;
  quranHabit?: string;
  eatsHalalStrictly: boolean;
  smokesOrDrinks: boolean;
  smokePreference?: string;
  dietPreference?: string;
  hasHijabOrBeard: boolean;

  livingArrangement?: string;
  languages: string[];
  interests: string[];

  educationLevel?: string;
  profession?: string;
  incomeRange?: string;

  marriageTimeline?: string;
  ageRangePreference?: { min: number; max: number };
  heightRangePreference?: { min: number; max: number };
  relocationWillingness?: string;
  waliInvolvement?: string;

  maritalStatus: string;
  hasChildren: boolean;
  wantsChildren: boolean;

  waliId?: mongoose.Types.ObjectId;
  waliName?: string;
  waliPhone?: string;
  waliEmail?: string;
  waliRelationship?: string;

  bio?: string;
  photos: string[];
  blurredPhotos: boolean;
  dealbreakers: string[];

  isSelfieVerified: boolean;
  verificationStatus: VerificationStatus;
  idDocumentType?: 'DRIVERS_LICENSE' | 'PASSPORT' | 'STATE_ID';
  idIssuingCountry?: string;
  nidNumber?: string;
  nidFrontImage?: string;
  nidBackImage?: string;
  liveSelfieImage?: string;
  verificationSubmittedAt?: Date;
  verificationReviewedAt?: Date;
  verificationReviewedBy?: mongoose.Types.ObjectId;
  rejectionReason?: string;

  isWaliSupervisionActive?: boolean;
  isIncognitoMode?: boolean;
  showInDiscovery?: boolean;
  showLastActive?: boolean;
  readinessScore?: number;
  readinessLevel?: 'EXPLORING' | 'GETTING_READY' | 'READY';
  readinessCategories?: Record<string, number>;
  readinessTakenAt?: Date;
  intentStatement?: string;
  wizardStepCompleted: number;
  isCompleted: boolean;
  completedSteps: string[];
  createdAt: Date;
  updatedAt: Date;
}

const ProfileSchema = new Schema<IProfile>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true, unique: true },
    fullName: { type: String, required: true },
    gender: { type: String, enum: ['MALE', 'FEMALE'], required: true },
    dateOfBirth: { type: Date, required: true },
    heightCm: { type: Number },
    city: { type: String, default: 'Not Set' },
    country: { type: String, default: 'Not Set' },
    location: { type: String },
    latitude: { type: Number },
    longitude: { type: Number },
    locationGeo: {
      type: {
        type: String,
        enum: ['Point'],
        default: 'Point',
      },
      coordinates: {
        type: [Number],
        default: [0, 0],
      },
    },

    sect: { type: String, default: 'Sunni' },
    practicingLevel: {
      type: String,
      default: 'ALWAYS_PRAYING',
    },
    prayerFrequency: { type: String },
    fastingPractice: { type: String },
    modestyPractice: { type: String },
    quranHabit: { type: String },
    eatsHalalStrictly: { type: Boolean, default: true },
    smokesOrDrinks: { type: Boolean, default: false },
    smokePreference: { type: String },
    dietPreference: { type: String },
    hasHijabOrBeard: { type: Boolean, default: false },

    livingArrangement: { type: String },
    languages: { type: [String], default: [] },
    interests: { type: [String], default: [] },

    educationLevel: { type: String },
    profession: { type: String },
    incomeRange: { type: String },

    marriageTimeline: { type: String },
    ageRangePreference: {
      min: { type: Number, default: 18 },
      max: { type: Number, default: 40 },
    },
    heightRangePreference: {
      min: { type: Number, default: 140 },
      max: { type: Number, default: 210 },
    },
    relocationWillingness: { type: String, default: 'WITHIN_COUNTRY' },
    waliInvolvement: { type: String },

    maritalStatus: { type: String, default: 'Single' },
    hasChildren: { type: Boolean, default: false },
    wantsChildren: { type: Boolean, default: true },

    waliId: { type: Schema.Types.ObjectId, ref: 'User' },
    waliName: { type: String },
    waliPhone: { type: String },
    waliEmail: { type: String },
    waliRelationship: { type: String },

    bio: { type: String },
    photos: { type: [String], default: [] },
    blurredPhotos: { type: Boolean, default: false },
    dealbreakers: { type: [String], default: [] },

    isSelfieVerified: { type: Boolean, default: false },
    verificationStatus: {
      type: String,
      enum: ['UNVERIFIED', 'PENDING_REVIEW', 'APPROVED', 'REJECTED'],
      default: 'UNVERIFIED',
    },
    idDocumentType: {
      type: String,
      enum: ['DRIVERS_LICENSE', 'PASSPORT', 'STATE_ID'],
      default: 'DRIVERS_LICENSE',
    },
    idIssuingCountry: { type: String, default: 'US' },
    nidNumber: { type: String },
    nidFrontImage: { type: String },
    nidBackImage: { type: String },
    liveSelfieImage: { type: String },
    verificationSubmittedAt: { type: Date },
    verificationReviewedAt: { type: Date },
    verificationReviewedBy: { type: Schema.Types.ObjectId, ref: 'User' },
    rejectionReason: { type: String },

    isWaliSupervisionActive: { type: Boolean, default: true },
    isIncognitoMode: { type: Boolean, default: false },
    showInDiscovery: { type: Boolean, default: true },
    showLastActive: { type: Boolean, default: true },
    readinessScore: { type: Number },
    readinessLevel: { type: String, enum: ['EXPLORING', 'GETTING_READY', 'READY'] },
    readinessCategories: { type: Schema.Types.Mixed },
    readinessTakenAt: { type: Date },
    intentStatement: { type: String, maxlength: 600 },
    wizardStepCompleted: { type: Number, default: 0 },
    completedSteps: { type: [String], default: [] },
    isCompleted: { type: Boolean, default: false },
  },
  { timestamps: true },
);
ProfileSchema.index({ locationGeo: '2dsphere' });
ProfileSchema.index({ gender: 1, showInDiscovery: 1, isIncognitoMode: 1, verificationStatus: 1 });

// ================= SWIPE MODEL =================
export interface ISwipe extends Document {
  swiperId: mongoose.Types.ObjectId;
  swipedId: mongoose.Types.ObjectId;
  action: SwipeAction;
  createdAt: Date;
}

const SwipeSchema = new Schema<ISwipe>(
  {
    swiperId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    swipedId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    action: { type: String, enum: ['PASS', 'LIKE', 'SUPERLIKE'], required: true },
  },
  { timestamps: true },
);
SwipeSchema.index({ swiperId: 1, swipedId: 1 }, { unique: true });

// ================= MATCH MODEL =================
export type RoadmapActivationStatus = 'NOT_STARTED' | 'PENDING_ACCEPTANCE' | 'ACTIVE' | 'DECLINED';

export interface IMatch extends Document {
  user1Id: mongoose.Types.ObjectId;
  user2Id: mongoose.Types.ObjectId;
  status: MatchStatus;
  compatibilityScore: number;
  currentStage: RoadmapStage;
  roadmapStatus?: RoadmapActivationStatus;
  roadmapInitiatedBy?: mongoose.Types.ObjectId;
  roadmapRequestedAt?: Date;
  roadmapStartedAt?: Date;
  currentStageStartedAt?: Date;
  stalledNotifiedAt?: Date;
  baseCompatibilityScore?: number;
  createdAt: Date;
  updatedAt: Date;
}

const MatchSchema = new Schema<IMatch>(
  {
    user1Id: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    user2Id: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    status: { type: String, enum: ['ACTIVE', 'UNMATCHED', 'STAGE_COMPLETED'], default: 'ACTIVE' },
    compatibilityScore: { type: Number, default: 0.0 },
    stalledNotifiedAt: { type: Date },
    baseCompatibilityScore: { type: Number },
    currentStage: {
      type: String,
      enum: [
        'STAGE_1_INTRO',
        'STAGE_2_VALUES',
        'STAGE_3_LIFESTYLE',
        'STAGE_4_DEEP_TOPICS',
        'STAGE_5_WALI_INVOLVEMENT',
        'STAGE_6_FAMILY_MEETING',
        'STAGE_7_FINAL_COMMITMENT',
      ],
      default: 'STAGE_1_INTRO',
    },
    roadmapStatus: {
      type: String,
      enum: ['NOT_STARTED', 'PENDING_ACCEPTANCE', 'ACTIVE', 'DECLINED'],
      default: 'NOT_STARTED',
    },
    roadmapInitiatedBy: { type: Schema.Types.ObjectId, ref: 'User' },
    roadmapRequestedAt: { type: Date },
    roadmapStartedAt: { type: Date, default: Date.now },
    currentStageStartedAt: { type: Date, default: Date.now },
  },
  { timestamps: true },
);
MatchSchema.index({ user1Id: 1, user2Id: 1 }, { unique: true });

// ================= ROADMAP PROGRESS MODEL =================
export interface ITopicDetail {
  topicKey: string;
  status: 'PENDING' | 'DISCUSSING' | 'AGREED';
  user1Agreed: boolean;
  user2Agreed: boolean;
  user1AgreedAt?: Date;
  user2AgreedAt?: Date;
  notes?: string;
  lastDiscussedAt?: Date;
}

export interface IRoadmapProgress extends Document {
  matchId: mongoose.Types.ObjectId;
  stage: RoadmapStage;
  stageStartedAt: Date;
  isUser1Approved: boolean;
  user1ApprovedAt?: Date;
  isUser2Approved: boolean;
  user2ApprovedAt?: Date;
  isWaliApproved: boolean;
  completedTopics: string[];
  topicDetails: ITopicDetail[];
  timeline?: string;
  isPaused: boolean;
  pauseReason?: string;
  userReflections: Array<{
    userId: mongoose.Types.ObjectId;
    intentAnswer?: string;
    timeline?: string;
    isReadyForFamily?: boolean;
    istikharaStatus?: string;
    notes?: string;
    updatedAt?: Date;
  }>;
  completedAt?: Date;
  notes?: string;
  createdAt: Date;
  updatedAt: Date;
}

const RoadmapProgressSchema = new Schema<IRoadmapProgress>(
  {
    matchId: { type: Schema.Types.ObjectId, ref: 'Match', required: true },
    stage: { type: String, required: true },
    stageStartedAt: { type: Date, default: Date.now },
    isUser1Approved: { type: Boolean, default: false },
    user1ApprovedAt: { type: Date },
    isUser2Approved: { type: Boolean, default: false },
    user2ApprovedAt: { type: Date },
    isWaliApproved: { type: Boolean, default: false },
    completedTopics: { type: [String], default: [] },
    topicDetails: {
      type: [
        {
          topicKey: { type: String, required: true },
          status: { type: String, enum: ['PENDING', 'DISCUSSING', 'AGREED'], default: 'PENDING' },
          user1Agreed: { type: Boolean, default: false },
          user2Agreed: { type: Boolean, default: false },
          user1AgreedAt: { type: Date },
          user2AgreedAt: { type: Date },
          notes: { type: String },
          lastDiscussedAt: { type: Date },
        },
      ],
      default: [],
    },
    timeline: { type: String },
    isPaused: { type: Boolean, default: false },
    pauseReason: { type: String },
    userReflections: {
      type: [
        {
          userId: { type: Schema.Types.ObjectId, ref: 'User' },
          intentAnswer: { type: String },
          timeline: { type: String },
          isReadyForFamily: { type: Boolean },
          istikharaStatus: { type: String },
          notes: { type: String },
          updatedAt: { type: Date, default: Date.now },
        },
      ],
      default: [],
    },
    completedAt: { type: Date },
    notes: { type: String },
  },
  { timestamps: true },
);
RoadmapProgressSchema.index({ matchId: 1, stage: 1 }, { unique: true });

// ================= BARAKAH MEETING MODEL =================
export interface IBarakahMeeting extends Document {
  matchId: mongoose.Types.ObjectId;
  hostUserId?: mongoose.Types.ObjectId;
  channelName: string;
  scheduledAt: Date;
  durationMin: number;
  waliUserId?: mongoose.Types.ObjectId;
  waliName?: string;
  waliRelationship?: string;
  waliEmail?: string;
  waliInviteTokenHash?: string;
  waliInviteExpiresAt?: Date;
  waliOtpHash?: string;
  waliOtpExpiresAt?: Date;
  waliOtpAttempts: number;
  waliOtpSentAt?: Date;
  isInvitationAccepted: boolean;
  agendaNote?: string;
  isCompleted: boolean;
  cancelledAt?: Date;
  cancelledBy?: mongoose.Types.ObjectId;
  reminder24hSentAt?: Date;
  reminder1hSentAt?: Date;
  createdAt: Date;
  updatedAt: Date;
}

const BarakahMeetingSchema = new Schema<IBarakahMeeting>(
  {
    matchId: { type: Schema.Types.ObjectId, ref: 'Match', required: true },
    hostUserId: { type: Schema.Types.ObjectId, ref: 'User' },
    channelName: { type: String, required: true },
    scheduledAt: { type: Date, required: true },
    durationMin: { type: Number, default: 30 },
    waliUserId: { type: Schema.Types.ObjectId, ref: 'User' },
    waliName: { type: String },
    waliRelationship: { type: String },
    waliEmail: { type: String, lowercase: true, trim: true },
    waliInviteTokenHash: { type: String, select: false },
    waliInviteExpiresAt: { type: Date },
    waliOtpHash: { type: String, select: false },
    waliOtpExpiresAt: { type: Date },
    waliOtpAttempts: { type: Number, default: 0 },
    waliOtpSentAt: { type: Date },
    isInvitationAccepted: { type: Boolean, default: false },
    agendaNote: { type: String, default: 'Initial respectful family introduction and values conversation.' },
    isCompleted: { type: Boolean, default: false },
    cancelledAt: { type: Date },
    cancelledBy: { type: Schema.Types.ObjectId, ref: 'User' },
    reminder24hSentAt: { type: Date },
    reminder1hSentAt: { type: Date },
  },
  { timestamps: true },
);

BarakahMeetingSchema.index({ isCompleted: 1, scheduledAt: 1 });

// ================= MESSAGE MODEL =================
export interface IMessage extends Document {
  matchId: mongoose.Types.ObjectId;
  senderId: mongoose.Types.ObjectId;
  receiverId: mongoose.Types.ObjectId;
  content: string;
  mediaUrl?: string;
  isRead: boolean;
  createdAt: Date;
}

const MessageSchema = new Schema<IMessage>(
  {
    matchId: { type: Schema.Types.ObjectId, ref: 'Match', required: true },
    senderId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    receiverId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    content: { type: String, default: '' },
    mediaUrl: { type: String },
    isRead: { type: Boolean, default: false },
  },
  { timestamps: true },
);

// ================= AZURA SESSION MODEL =================
export interface IAzuraSession extends Document {
  userId: mongoose.Types.ObjectId;
  targetProfileId?: mongoose.Types.ObjectId;
  category?: string;
  messages: Array<{
    role: 'system' | 'user' | 'assistant';
    content: string;
    actionSuggestions?: string[];
    createdAt?: Date;
  }>;
  createdAt: Date;
  updatedAt: Date;
}

const AzuraSessionSchema = new Schema<IAzuraSession>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    targetProfileId: { type: Schema.Types.ObjectId, ref: 'Profile' },
    category: { type: String, default: 'general' },
    messages: {
      type: [
        {
          role: { type: String, enum: ['system', 'user', 'assistant'], required: true },
          content: { type: String, required: true },
          actionSuggestions: { type: [String], default: [] },
          createdAt: { type: Date, default: Date.now },
        },
      ],
      default: [],
    },
  },
  { timestamps: true },
);

AzuraSessionSchema.index({ userId: 1, updatedAt: -1 });

// ================= AZURA CONSENT, PRIVACY & USAGE =================
export interface IAzuraSettings extends Document {
  userId: mongoose.Types.ObjectId;
  /** Version of the consent text the user agreed to; unset = no consent. */
  consentVersion?: number;
  consentAt?: Date;
  shareMyProfile: boolean;
  shareMatchProfile: boolean;
}
const AzuraSettingsSchema = new Schema<IAzuraSettings>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true, unique: true },
    consentVersion: { type: Number },
    consentAt: { type: Date },
    shareMyProfile: { type: Boolean, default: false },
    shareMatchProfile: { type: Boolean, default: false },
  },
  { timestamps: true },
);

export interface IAzuraUsage extends Document {
  userId: mongoose.Types.ObjectId;
  dateKey: string; // YYYY-MM-DD (UTC)
  count: number;
  createdAt: Date;
}
const AzuraUsageSchema = new Schema<IAzuraUsage>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    dateKey: { type: String, required: true },
    count: { type: Number, default: 0 },
  },
  { timestamps: true },
);
// The unique index is what makes the daily limit safe under concurrent requests.
AzuraUsageSchema.index({ userId: 1, dateKey: 1 }, { unique: true });
AzuraUsageSchema.index({ createdAt: 1 }, { expireAfterSeconds: 7 * 24 * 60 * 60 });

// ================= GUIDED TOPIC ANSWERS & COMPATIBILITY HISTORY =================
export interface ITopicAnswer extends Document {
  matchId: mongoose.Types.ObjectId;
  userId: mongoose.Types.ObjectId;
  topicKey: string;
  answers: Record<string, number>; // questionId -> chosen option index
  note?: string;
  createdAt: Date;
  updatedAt: Date;
}
const TopicAnswerSchema = new Schema<ITopicAnswer>(
  {
    matchId: { type: Schema.Types.ObjectId, ref: 'Match', required: true },
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    topicKey: { type: String, required: true },
    answers: { type: Schema.Types.Mixed, default: {} },
    note: { type: String, maxlength: 500 },
  },
  { timestamps: true },
);
TopicAnswerSchema.index({ matchId: 1, topicKey: 1, userId: 1 }, { unique: true });

export interface ICompatibilitySnapshot extends Document {
  matchId: mongoose.Types.ObjectId;
  version: number;
  score: number;
  baseScore: number;
  trigger: string;
  topics: Array<{ topicKey: string; alignment: number; label: string; delta: number }>;
  warnings: string[];
  changes: Array<{ topicKey: string; title: string; delta: number; label: string; note: string }>;
  previousScore: number;
  summary?: string;
  createdAt: Date;
}
const CompatibilitySnapshotSchema = new Schema<ICompatibilitySnapshot>(
  {
    matchId: { type: Schema.Types.ObjectId, ref: 'Match', required: true },
    version: { type: Number, required: true },
    score: { type: Number, required: true },
    baseScore: { type: Number, required: true },
    previousScore: { type: Number, required: true },
    trigger: { type: String, default: 'MANUAL' },
    topics: { type: Schema.Types.Mixed, default: [] },
    warnings: { type: [String], default: [] },
    changes: { type: Schema.Types.Mixed, default: [] },
    summary: { type: String },
  },
  { timestamps: { createdAt: true, updatedAt: false } },
);
CompatibilitySnapshotSchema.index({ matchId: 1, version: 1 }, { unique: true });

// ================= DAILY CURATED MATCHES =================
export interface IDailyMatch extends Document {
  userId: mongoose.Types.ObjectId;
  dateKey: string; // YYYY-MM-DD in the user's local day
  profileUserIds: mongoose.Types.ObjectId[];
  createdAt: Date;
}

const DailyMatchSchema = new Schema<IDailyMatch>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    dateKey: { type: String, required: true },
    profileUserIds: { type: [Schema.Types.ObjectId], default: [] },
  },
  { timestamps: true },
);
DailyMatchSchema.index({ userId: 1, dateKey: 1 }, { unique: true });

// ================= UMMAH FORUM MODELS =================
export interface IUmmahPost extends Document {
  userId: mongoose.Types.ObjectId;
  title: string;
  content: string;
  category: string;
  isAnonymous: boolean;
  likesCount: number;
  commentsCount: number;
  status: 'ACTIVE' | 'LOCKED' | 'FLAGGED' | 'DELETED';
  createdAt: Date;
  updatedAt: Date;
}

const UmmahPostSchema = new Schema<IUmmahPost>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    title: { type: String, required: true, trim: true },
    content: { type: String, required: true },
    category: { type: String, default: 'Halal Marriage' },
    isAnonymous: { type: Boolean, default: false },
    likesCount: { type: Number, default: 0 },
    commentsCount: { type: Number, default: 0 },
    status: { type: String, enum: ['ACTIVE', 'LOCKED', 'FLAGGED', 'DELETED'], default: 'ACTIVE' },
  },
  { timestamps: true },
);
UmmahPostSchema.index({ category: 1, createdAt: -1 });
UmmahPostSchema.index({ status: 1, createdAt: -1 });

export interface IUmmahComment extends Document {
  postId: mongoose.Types.ObjectId;
  userId: mongoose.Types.ObjectId;
  content: string;
  isAnonymous: boolean;
  status: 'ACTIVE' | 'FLAGGED' | 'DELETED';
  createdAt: Date;
  updatedAt: Date;
}

const UmmahCommentSchema = new Schema<IUmmahComment>(
  {
    postId: { type: Schema.Types.ObjectId, ref: 'UmmahPost', required: true, index: true },
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    content: { type: String, required: true },
    isAnonymous: { type: Boolean, default: false },
    status: { type: String, enum: ['ACTIVE', 'FLAGGED', 'DELETED'], default: 'ACTIVE' },
  },
  { timestamps: true },
);

export interface IUmmahLike extends Document {
  postId: mongoose.Types.ObjectId;
  userId: mongoose.Types.ObjectId;
  createdAt: Date;
}

const UmmahLikeSchema = new Schema<IUmmahLike>(
  {
    postId: { type: Schema.Types.ObjectId, ref: 'UmmahPost', required: true },
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { timestamps: true },
);
UmmahLikeSchema.index({ postId: 1, userId: 1 }, { unique: true });

export interface IUmmahResource extends Document {
  title: string;
  slug: string;
  category: string;
  readTime: string;
  iconName: string;
  thumbnailUrl?: string;
  content: string;
  author: string;
  isPublished: boolean;
  orderIndex: number;
  createdAt: Date;
  updatedAt: Date;
}

const UmmahResourceSchema = new Schema<IUmmahResource>(
  {
    title: { type: String, required: true },
    slug: { type: String, required: true, unique: true },
    category: { type: String, required: true },
    readTime: { type: String, default: '5 min read' },
    iconName: { type: String, default: 'menu_book_rounded' },
    thumbnailUrl: { type: String },
    content: { type: String, required: true },
    author: { type: String, default: 'HalalSwipe Editorial' },
    isPublished: { type: Boolean, default: true },
    orderIndex: { type: Number, default: 0 },
  },
  { timestamps: true },
);
UmmahResourceSchema.index({ isPublished: 1, orderIndex: 1 });

// ================= SAFETY & MODERATION MODELS =================
export interface ISafetyReportSnapshot {
  postTitle?: string;
  postContent?: string;
  postCategory?: string;
  commentContent?: string;
  reportedName?: string;
  reportedEmail?: string;
  isAnonymous?: boolean;
}

export interface ISafetyReport extends Document {
  reporterId: mongoose.Types.ObjectId;
  reportedId?: mongoose.Types.ObjectId;
  targetType?: 'USER' | 'POST' | 'COMMENT';
  targetPostId?: mongoose.Types.ObjectId;
  targetCommentId?: mongoose.Types.ObjectId;
  targetSnapshot?: ISafetyReportSnapshot;
  reason: string;
  description?: string;
  status: string;
  reviewedBy?: mongoose.Types.ObjectId;
  reviewedAt?: Date;
  actionTaken?: string;
  createdAt: Date;
}

const SafetyReportSchema = new Schema<ISafetyReport>(
  {
    reporterId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    reportedId: { type: Schema.Types.ObjectId, ref: 'User' },
    targetType: { type: String, enum: ['USER', 'POST', 'COMMENT'], default: 'USER' },
    targetPostId: { type: Schema.Types.ObjectId, ref: 'UmmahPost' },
    targetCommentId: { type: Schema.Types.ObjectId, ref: 'UmmahComment' },
    targetSnapshot: {
      postTitle: { type: String },
      postContent: { type: String },
      postCategory: { type: String },
      commentContent: { type: String },
      reportedName: { type: String },
      reportedEmail: { type: String },
      isAnonymous: { type: Boolean },
    },
    reason: { type: String, required: true },
    description: { type: String },
    status: { type: String, default: 'PENDING' },
    reviewedBy: { type: Schema.Types.ObjectId, ref: 'User' },
    reviewedAt: { type: Date },
    actionTaken: { type: String },
  },
  { timestamps: true },
);

export interface IUserBlock extends Document {
  blockerId: mongoose.Types.ObjectId;
  blockedId: mongoose.Types.ObjectId;
  createdAt: Date;
}

const UserBlockSchema = new Schema<IUserBlock>(
  {
    blockerId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    blockedId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { timestamps: true },
);
UserBlockSchema.index({ blockerId: 1, blockedId: 1 }, { unique: true });

// Export Mongoose Models
export const User: Model<IUser> = mongoose.models.User || mongoose.model<IUser>('User', UserSchema);
export const Profile: Model<IProfile> = mongoose.models.Profile || mongoose.model<IProfile>('Profile', ProfileSchema);
export const Swipe: Model<ISwipe> = mongoose.models.Swipe || mongoose.model<ISwipe>('Swipe', SwipeSchema);
export const Match: Model<IMatch> = mongoose.models.Match || mongoose.model<IMatch>('Match', MatchSchema);
export const RoadmapProgress: Model<IRoadmapProgress> =
  mongoose.models.RoadmapProgress || mongoose.model<IRoadmapProgress>('RoadmapProgress', RoadmapProgressSchema);
export const BarakahMeeting: Model<IBarakahMeeting> =
  mongoose.models.BarakahMeeting || mongoose.model<IBarakahMeeting>('BarakahMeeting', BarakahMeetingSchema);
export const Message: Model<IMessage> = mongoose.models.Message || mongoose.model<IMessage>('Message', MessageSchema);
export const AzuraSession: Model<IAzuraSession> =
  mongoose.models.AzuraSession || mongoose.model<IAzuraSession>('AzuraSession', AzuraSessionSchema);
export const AzuraSettings: Model<IAzuraSettings> =
  mongoose.models.AzuraSettings || mongoose.model<IAzuraSettings>('AzuraSettings', AzuraSettingsSchema);
export const AzuraUsage: Model<IAzuraUsage> =
  mongoose.models.AzuraUsage || mongoose.model<IAzuraUsage>('AzuraUsage', AzuraUsageSchema);
export const TopicAnswer: Model<ITopicAnswer> =
  mongoose.models.TopicAnswer || mongoose.model<ITopicAnswer>('TopicAnswer', TopicAnswerSchema);
export const CompatibilitySnapshot: Model<ICompatibilitySnapshot> =
  mongoose.models.CompatibilitySnapshot || mongoose.model<ICompatibilitySnapshot>('CompatibilitySnapshot', CompatibilitySnapshotSchema);
export const DailyMatch: Model<IDailyMatch> =
  mongoose.models.DailyMatch || mongoose.model<IDailyMatch>('DailyMatch', DailyMatchSchema);
export const UmmahPost: Model<IUmmahPost> =
  mongoose.models.UmmahPost || mongoose.model<IUmmahPost>('UmmahPost', UmmahPostSchema);
export const UmmahComment: Model<IUmmahComment> =
  mongoose.models.UmmahComment || mongoose.model<IUmmahComment>('UmmahComment', UmmahCommentSchema);
export const UmmahLike: Model<IUmmahLike> =
  mongoose.models.UmmahLike || mongoose.model<IUmmahLike>('UmmahLike', UmmahLikeSchema);
export const UmmahResource: Model<IUmmahResource> =
  mongoose.models.UmmahResource || mongoose.model<IUmmahResource>('UmmahResource', UmmahResourceSchema);
export const SafetyReport: Model<ISafetyReport> =
  mongoose.models.SafetyReport || mongoose.model<ISafetyReport>('SafetyReport', SafetyReportSchema);
export const UserBlock: Model<IUserBlock> =
  mongoose.models.UserBlock || mongoose.model<IUserBlock>('UserBlock', UserBlockSchema);
