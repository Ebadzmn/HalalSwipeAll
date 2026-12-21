import jwt from 'jsonwebtoken';
import { env } from '../../config/env.config';
import { AuthUserPayload } from '../interfaces/authenticated-request.interface';

export interface WaliGuestPayload {
  type: 'WALI_GUEST';
  meetingId: string;
  waliEmail: string;
  waliName?: string;
}

export class JwtUtil {
  static generateAccessToken(payload: AuthUserPayload): string {
    return jwt.sign(payload, env.JWT_ACCESS_SECRET, {
      expiresIn: env.JWT_ACCESS_EXPIRES_IN as any,
    });
  }

  static generateRefreshToken(payload: AuthUserPayload): string {
    return jwt.sign(payload, env.JWT_REFRESH_SECRET, {
      expiresIn: env.JWT_REFRESH_EXPIRES_IN as any,
    });
  }

  static verifyAccessToken(token: string): AuthUserPayload {
    return jwt.verify(token, env.JWT_ACCESS_SECRET) as AuthUserPayload;
  }

  static verifyRefreshToken(token: string): AuthUserPayload {
    return jwt.verify(token, env.JWT_REFRESH_SECRET) as AuthUserPayload;
  }

  static generateWaliGuestToken(
    payload: Omit<WaliGuestPayload, 'type'>,
    expiresInSeconds = 10800,
  ): string {
    return jwt.sign({ ...payload, type: 'WALI_GUEST' }, env.JWT_ACCESS_SECRET, {
      expiresIn: expiresInSeconds,
    });
  }

  static verifyWaliGuestToken(token: string): WaliGuestPayload {
    const decoded = jwt.verify(token, env.JWT_ACCESS_SECRET) as Partial<WaliGuestPayload>;
    if (decoded.type !== 'WALI_GUEST' || !decoded.meetingId || !decoded.waliEmail) {
      throw new Error('Invalid Wali guest token');
    }
    return decoded as WaliGuestPayload;
  }
}
