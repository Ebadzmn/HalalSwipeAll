import { User } from './user.types';

export interface UmmahPost {
  _id: string;
  userId: User | string;
  title: string;
  content: string;
  category: string;
  isAnonymous: boolean;
  likesCount: number;
  commentsCount: number;
  status: 'ACTIVE' | 'LOCKED' | 'FLAGGED' | 'DELETED';
  createdAt: string;
  updatedAt: string;
}

export interface UmmahResource {
  _id: string;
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
  createdAt: string;
  updatedAt: string;
}
