import {
  Home,
  Users,
  ShieldCheck,
  ShieldAlert,
  BookOpen,
  Settings,
} from 'lucide-react';

export interface NavItem {
  title: string;
  href: string;
  icon: any;
  section: 'workspace' | 'community' | 'system';
  countKey?: 'pendingVerifications' | 'pendingReports';
  tag?: { label: string; tone: 'mint' | 'blue' };
}

export const NAV_ITEMS: NavItem[] = [
  {
    title: 'Dashboard',
    href: '/',
    icon: Home,
    section: 'workspace',
  },
  {
    title: 'Verifications',
    href: '/verifications',
    icon: ShieldCheck,
    section: 'workspace',
    countKey: 'pendingVerifications',
    tag: { label: 'ID', tone: 'mint' },
  },
  {
    title: 'Safety Reports',
    href: '/reports',
    icon: ShieldAlert,
    section: 'workspace',
    countKey: 'pendingReports',
  },
  {
    title: 'Members & Wali',
    href: '/users',
    icon: Users,
    section: 'community',
  },
  {
    title: 'Ummah Hub',
    href: '/ummah',
    icon: BookOpen,
    section: 'community',
    tag: { label: 'LIVE', tone: 'blue' },
  },
  {
    title: 'Settings',
    href: '/settings',
    icon: Settings,
    section: 'system',
  },
];
