import { Request } from 'express';

export interface AuthUserPayload {
  id: string;
  email: string;
  role: 'USER' | 'WALI' | 'MODERATOR' | 'ADMIN';
}

export interface AuthenticatedRequest extends Request {
  user?: AuthUserPayload;
}
