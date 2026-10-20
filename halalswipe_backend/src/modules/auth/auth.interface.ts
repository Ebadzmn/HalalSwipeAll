import { Role } from '../../database/models';

export interface RegisterDto {
  email: string;
  password: string;
  phoneNumber?: string;
  fullName: string;
  gender?: 'MALE' | 'FEMALE' | 'Brother' | 'Sister';
  dateOfBirth?: string;
  role?: Role;
}

export interface LoginDto {
  email: string;
  password: string;
}

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

export interface AuthResult {
  user: {
    id: string;
    email: string;
    role: Role;
    isVerified: boolean;
    hasProfile: boolean;
    isProfileCompleted?: boolean;
    wizardStepCompleted?: number;
    verificationStatus?: string;
  };
  tokens: AuthTokens;
}
