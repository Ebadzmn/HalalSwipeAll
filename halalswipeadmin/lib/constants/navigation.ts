import {
  LayoutDashboard,
  Users,
  ShieldCheck,
  AlertTriangle,
  BookOpen,
  Settings,
} from 'lucide-react';

export interface NavItem {
  title: string;
  href: string;
  icon: any;
  badgeCount?: number;
}

export const NAV_ITEMS: NavItem[] = [
  {
    title: 'Overview',
    href: '/',
    icon: LayoutDashboard,
  },
  {
    title: 'Users',
    href: '/users',
    icon: Users,
  },
  {
    title: 'Verifications',
    href: '/verifications',
    icon: ShieldCheck,
  },
  {
    title: 'Safety Reports',
    href: '/reports',
    icon: AlertTriangle,
  },
  {
    title: 'Ummah Community',
    href: '/ummah',
    icon: BookOpen,
  },
  {
    title: 'Settings',
    href: '/settings',
    icon: Settings,
  },
];
