export type Role = 'USER' | 'WALI' | 'MODERATOR' | 'ADMIN';
export type Gender = 'MALE' | 'FEMALE';
export type VerificationStatus = 'UNVERIFIED' | 'PENDING_REVIEW' | 'APPROVED' | 'REJECTED';

export interface User {
  _id: string;
  email: string;
  phoneNumber?: string;
  role: Role;
  isVerified: boolean;
  isPhoneVerified: boolean;
  createdAt: string;
  updatedAt: string;
  profile?: Profile;
}

export interface Profile {
  _id: string;
  userId: string;
  fullName: string;
  gender: Gender;
  dateOfBirth: string;
  heightCm?: number;
  city: string;
  country: string;
  location?: string;
  sect: string;
  practicingLevel: string;
  educationLevel?: string;
  profession?: string;
  bio?: string;
  photos: string[];
  blurredPhotos: boolean;
  isSelfieVerified: boolean;
  verificationStatus: VerificationStatus;
  nidNumber?: string;
  nidFrontImage?: string;
  nidBackImage?: string;
  liveSelfieImage?: string;
  verificationSubmittedAt?: string;
  verificationReviewedAt?: string;
  rejectionReason?: string;
  isIncognitoMode?: boolean;
  showInDiscovery?: boolean;
  isCompleted: boolean;
  waliName?: string;
  waliPhone?: string;
  waliEmail?: string;
  waliRelationship?: string;
  createdAt: string;
  updatedAt: string;
}

export interface UserFilterParams {
  search?: string;
  gender?: Gender | 'ALL';
  role?: Role | 'ALL';
  isSelfieVerified?: boolean | 'ALL';
  page?: number;
  limit?: number;
}
