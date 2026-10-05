import jwt from 'jsonwebtoken';
import { env } from '../../config/env.config';
import { AuthUserPayload } from '../interfaces/authenticated-request.interface';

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
}
