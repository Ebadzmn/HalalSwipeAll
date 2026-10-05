import { z } from 'zod';
import { RegexPatterns } from '../../common/constants/regex';

export const registerSchema = z.object({
  body: z.object({
    email: z.string().email('Invalid email address'),
    password: z
      .string()
      .min(6, 'Password must be at least 6 characters long'),
    phoneNumber: z.string().optional(),
    fullName: z.string().min(2, 'Full name must be at least 2 characters'),
    gender: z.enum(['MALE', 'FEMALE', 'Brother', 'Sister']).optional(),
    dateOfBirth: z
      .string()
      .refine((val) => !isNaN(Date.parse(val)), {
        message: 'Invalid date format (use YYYY-MM-DD)',
      })
      .optional(),
    role: z.enum(['USER', 'WALI', 'MODERATOR', 'ADMIN']).optional(),
  }),
});

export const loginSchema = z.object({
  body: z.object({
    email: z.string().email('Invalid email address'),
    password: z.string().min(1, 'Password is required'),
  }),
});

export const refreshTokenSchema = z.object({
  body: z.object({
    refreshToken: z.string().min(1, 'Refresh token is required'),
  }),
});

export const verifyOtpSchema = z.object({
  body: z.object({
    email: z.string().email(),
    otp: z.string().length(6, 'OTP must be 6 digits'),
  }),
});
