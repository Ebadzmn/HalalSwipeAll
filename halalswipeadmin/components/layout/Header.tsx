'use client';

import React, { useEffect, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import Link from 'next/link';
import * as DialogPrimitive from '@radix-ui/react-dialog';
import { useTheme } from 'next-themes';
import {
  Menu,
  Search,
  Bell,
  ShieldCheck,
  Moon,
  Sun,
  ChevronRight,
  LogOut,
  Settings,
  X,
} from 'lucide-react';
import { authService } from '@/lib/services/auth.service';
import { statService } from '@/lib/services/stat.service';
import { User } from '@/lib/types';
import { NAV_ITEMS } from '@/lib/constants/navigation';
import { SidebarContent } from './Sidebar';
import { Button } from '@/components/ui/button';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';

export const Header: React.FC = () => {
  const pathname = usePathname();
  const router = useRouter();
  const { resolvedTheme, setTheme } = useTheme();
  const [mounted, setMounted] = useState(false);
  const [currentUser, setCurrentUser] = useState<User | null>(null);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [counts, setCounts] = useState({ pendingReports: 0, pendingVerifications: 0 });

  useEffect(() => {
    setMounted(true);
    const user = authService.getCurrentUser();
    if (user) setCurrentUser(user);
    statService
      .getDashboardStats()
      .then((s) => {
        if (s) {
          setCounts({
            pendingReports: s.pendingReports || 0,
            pendingVerifications: s.pendingVerifications || 0,
          });
        }
      })
      .catch(() => {});
  }, [pathname]);

  const activeNav =
    NAV_ITEMS.find(
      (item) => pathname === item.href || (item.href !== '/' && pathname.startsWith(item.href))
    ) || NAV_ITEMS[0];

  const sectionLabel =
    activeNav.section === 'workspace'
      ? 'Workspace'
      : activeNav.section === 'community'
        ? 'Community'
        : 'System';

  const initials = currentUser?.email ? currentUser.email.substring(0, 2).toUpperCase() : 'HS';
  const isDark = mounted && resolvedTheme === 'dark';

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchQuery.trim()) {
      router.push('/users');
    }
  };

  return (
    <header className="h-14 bg-background/90 backdrop-blur-md border-b border-border px-4 sm:px-8 flex items-center justify-between sticky top-0 z-20">
      {/* Left Breadcrumb matching "Workspace > Dashboard" */}
      <div className="flex items-center gap-2.5 min-w-0">
        <DialogPrimitive.Root open={mobileOpen} onOpenChange={setMobileOpen}>
          <DialogPrimitive.Trigger asChild>
            <Button
              type="button"
              variant="ghost"
              size="icon"
              aria-label="Open navigation menu"
              className="lg:hidden h-8 w-8"
            >
              <Menu className="w-4.5 h-4.5" />
            </Button>
          </DialogPrimitive.Trigger>
          <DialogPrimitive.Portal>
            <DialogPrimitive.Overlay className="radix-overlay fixed inset-0 z-50 bg-black/50 backdrop-blur-[2px] lg:hidden" />
            <DialogPrimitive.Content className="fixed left-0 top-0 bottom-0 z-50 w-[252px] bg-sidebar border-r border-sidebar-border shadow-xl focus:outline-none lg:hidden">
              <DialogPrimitive.Title className="sr-only">Navigation Menu</DialogPrimitive.Title>
              <DialogPrimitive.Description className="sr-only">
                HalalSwipe Admin Navigation
              </DialogPrimitive.Description>
              <DialogPrimitive.Close
                aria-label="Close menu"
                className="absolute right-3 top-3 w-8 h-8 inline-flex items-center justify-center rounded-md text-muted-foreground hover:text-foreground"
              >
                <X className="w-4 h-4" />
              </DialogPrimitive.Close>
              <SidebarContent onNavigate={() => setMobileOpen(false)} />
            </DialogPrimitive.Content>
          </DialogPrimitive.Portal>
        </DialogPrimitive.Root>

        <div className="flex items-center gap-1.5 text-[13px]">
          <span className="text-muted-foreground hidden sm:inline">{sectionLabel}</span>
          <ChevronRight className="w-3.5 h-3.5 text-tertiary-foreground hidden sm:inline" />
          <span className="font-semibold text-foreground truncate">{activeNav.title}</span>
        </div>
      </div>

      {/* Right Controls: Search ⌘K + Badged Notification Icons + Theme Moon + Avatar */}
      <div className="flex items-center gap-2 sm:gap-3">
        <form onSubmit={handleSearchSubmit} className="relative hidden md:block w-56">
          <Search className="w-3.5 h-3.5 text-tertiary-foreground absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search..."
            aria-label="Quick search"
            className="w-full h-8.5 pl-8.5 pr-11 rounded-[9px] bg-card border border-input-border text-xs text-foreground placeholder:text-tertiary-foreground focus:outline-none focus:border-primary focus:ring-3 focus:ring-ring transition-all"
          />
          <kbd className="pointer-events-none absolute right-2 top-1/2 -translate-y-1/2 font-mono text-[10px] text-tertiary-foreground bg-muted border border-border px-1.5 py-0.5 rounded-[5px]">
            ⌘K
          </kbd>
        </form>

        {/* Safety Reports Bell with Coral Badge */}
        <Link
          href="/reports"
          aria-label="Safety Reports"
          className="relative w-8.5 h-8.5 inline-flex items-center justify-center rounded-[9px] text-muted-foreground hover:text-foreground hover:bg-card transition-colors"
        >
          <Bell className="w-4 h-4" />
          {counts.pendingReports > 0 && (
            <span className="absolute top-1 right-1 min-w-[15px] h-[15px] px-1 rounded-full bg-rose-500 text-white font-mono text-[9px] font-bold flex items-center justify-center leading-none">
              {counts.pendingReports}
            </span>
          )}
        </Link>

        {/* Pending Verifications Icon with Teal/Blue Badge */}
        <Link
          href="/verifications"
          aria-label="Pending Verifications"
          className="relative w-8.5 h-8.5 inline-flex items-center justify-center rounded-[9px] text-muted-foreground hover:text-foreground hover:bg-card transition-colors"
        >
          <ShieldCheck className="w-4 h-4" />
          {counts.pendingVerifications > 0 && (
            <span className="absolute top-1 right-1 min-w-[15px] h-[15px] px-1 rounded-full bg-sky-500 text-white font-mono text-[9px] font-bold flex items-center justify-center leading-none">
              {counts.pendingVerifications}
            </span>
          )}
        </Link>

        {/* Minimal Moon / Sun Toggle */}
        <button
          type="button"
          aria-label={isDark ? 'Switch to light mode' : 'Switch to dark mode'}
          onClick={() => setTheme(isDark ? 'light' : 'dark')}
          className="w-8.5 h-8.5 inline-flex items-center justify-center rounded-[9px] text-muted-foreground hover:text-foreground hover:bg-card transition-colors cursor-pointer"
        >
          {isDark ? <Sun className="w-4 h-4 text-amber-400" /> : <Moon className="w-4 h-4" />}
        </button>

        {/* Indigo/Blue Circular Avatar */}
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <button
              type="button"
              aria-label="Admin menu"
              className="w-8 h-8 rounded-full bg-indigo-600 text-white font-semibold text-xs flex items-center justify-center shadow-xs hover:opacity-95 transition-opacity cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              {initials}
            </button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end" className="w-52">
            <DropdownMenuLabel>{currentUser?.email || 'admin@halalswipe.com'}</DropdownMenuLabel>
            <DropdownMenuSeparator />
            <DropdownMenuItem asChild>
              <Link href="/settings">
                <Settings className="w-3.5 h-3.5 text-muted-foreground" />
                <span>Settings</span>
              </Link>
            </DropdownMenuItem>
            <DropdownMenuSeparator />
            <DropdownMenuItem
              onClick={() => authService.logout()}
              className="text-destructive focus:text-destructive focus:bg-destructive-soft"
            >
              <LogOut className="w-3.5 h-3.5" />
              <span>Sign out</span>
            </DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>
      </div>
    </header>
  );
};
