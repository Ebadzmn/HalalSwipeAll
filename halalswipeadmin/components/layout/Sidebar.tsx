'use client';

import React, { useEffect, useLayoutEffect, useRef, useState } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { NAV_ITEMS } from '@/lib/constants/navigation';
import { ChevronsUpDown, LogOut, Settings } from 'lucide-react';
import { authService } from '@/lib/services/auth.service';
import { statService } from '@/lib/services/stat.service';
import { User } from '@/lib/types';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { cn } from '@/lib/utils/cn';

interface SidebarContentProps {
  onNavigate?: () => void;
}

export const SidebarContent: React.FC<SidebarContentProps> = ({ onNavigate }) => {
  const pathname = usePathname();
  const [counts, setCounts] = useState<{ pendingVerifications?: number; pendingReports?: number }>({});
  const [currentUser, setCurrentUser] = useState<User | null>(null);

  const navRef = useRef<HTMLElement | null>(null);
  const itemRefs = useRef<Record<string, HTMLAnchorElement | null>>({});
  const [indicator, setIndicator] = useState<{ top: number; height: number; ready: boolean }>({
    top: 0,
    height: 36,
    ready: false,
  });

  useEffect(() => {
    const u = authService.getCurrentUser();
    if (u) setCurrentUser(u);
  }, []);

  useEffect(() => {
    let mounted = true;
    statService
      .getDashboardStats()
      .then((s) => {
        if (mounted && s) {
          setCounts({
            pendingVerifications: s.pendingVerifications || 0,
            pendingReports: s.pendingReports || 0,
          });
        }
      })
      .catch(() => {});
    return () => {
      mounted = false;
    };
  }, [pathname]);

  const activeItem =
    NAV_ITEMS.find(
      (item) => pathname === item.href || (item.href !== '/' && pathname.startsWith(item.href))
    ) || NAV_ITEMS[0];

  useLayoutEffect(() => {
    const updatePosition = () => {
      const nav = navRef.current;
      const el = itemRefs.current[activeItem.href];
      if (!nav || !el) return;
      const navRect = nav.getBoundingClientRect();
      const elRect = el.getBoundingClientRect();
      setIndicator({
        top: elRect.top - navRect.top + nav.scrollTop,
        height: elRect.height,
        ready: true,
      });
    };
    updatePosition();
    window.addEventListener('resize', updatePosition);
    return () => window.removeEventListener('resize', updatePosition);
  }, [activeItem.href, counts]);

  const workspaceItems = NAV_ITEMS.filter((i) => i.section === 'workspace');
  const communityItems = NAV_ITEMS.filter((i) => i.section === 'community');
  const systemItems = NAV_ITEMS.filter((i) => i.section === 'system');

  const displayName = currentUser?.email ? currentUser.email.split('@')[0] : 'Admin';
  const initials = displayName.substring(0, 2).toUpperCase();

  const renderItem = (item: (typeof NAV_ITEMS)[number]) => {
    const isActive = activeItem.href === item.href;
    const Icon = item.icon;
    const badgeVal = item.countKey ? counts[item.countKey] : undefined;

    return (
      <Link
        key={item.href}
        ref={(el) => {
          itemRefs.current[item.href] = el;
        }}
        href={item.href}
        onClick={onNavigate}
        className={cn(
          'relative z-10 group flex items-center gap-2.5 h-9 px-3 rounded-[9px] text-[13px] transition-[color,transform] duration-200 ease-[var(--ease-out-craft)] active:scale-[0.98]',
          'focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring',
          isActive
            ? 'text-primary font-semibold'
            : 'text-muted-foreground hover:text-foreground hover:bg-muted/80 font-medium'
        )}
      >
        <Icon
          className={cn(
            'w-4 h-4 shrink-0 transition-[color,transform] duration-200 ease-[var(--ease-out-craft)] group-hover:scale-105',
            isActive ? 'text-primary' : 'text-tertiary-foreground group-hover:text-foreground'
          )}
        />
        <span className="truncate">{item.title}</span>

        {typeof badgeVal === 'number' && badgeVal > 0 ? (
          <span
            className={cn(
              'ml-auto font-mono tabular-nums text-[10px] px-1.5 py-0.5 rounded-full font-semibold leading-none',
              item.countKey === 'pendingReports'
                ? 'bg-destructive-soft text-destructive'
                : 'bg-warning-soft text-warning'
            )}
          >
            {badgeVal}
          </span>
        ) : item.tag ? (
          <span
            className={cn(
              'ml-auto font-mono text-[9.5px] px-1.5 py-0.5 rounded-full font-semibold leading-none tracking-[0.04em]',
              item.tag.tone === 'mint'
                ? 'bg-success-soft text-success'
                : 'bg-primary text-primary-foreground'
            )}
          >
            {item.tag.label}
          </span>
        ) : null}
      </Link>
    );
  };

  return (
    <div className="flex flex-col h-full bg-sidebar text-sidebar-foreground select-none">
      {/* Brand Header matching Adminator */}
      <div className="h-16 flex items-center gap-3 px-5">
        <div className="w-8 h-8 rounded-[9px] bg-primary text-primary-foreground flex items-center justify-center font-bold text-sm shadow-[0_2px_8px_rgba(37,99,235,0.3)] shrink-0">
          H
        </div>
        <div className="min-w-0">
          <div className="text-[15px] font-bold tracking-[-0.02em] text-foreground leading-none">
            HalalSwipe
          </div>
          <div className="font-mono text-[10px] text-tertiary-foreground mt-1 leading-none">
            v2.4.0 · admin
          </div>
        </div>
      </div>

      {/* Navigation Sections with Sliding Ice-Blue Active Pill + Left Blue Bar */}
      <nav
        ref={navRef}
        aria-label="Primary navigation"
        className="relative flex-1 py-3 px-3 space-y-5 overflow-y-auto"
      >
        <div
          aria-hidden="true"
          className={cn(
            'pointer-events-none absolute left-3 right-3 top-0 z-0 rounded-[9px] bg-sidebar-accent',
            'before:content-[""] before:absolute before:left-0 before:top-1.5 before:bottom-1.5 before:w-[3px] before:rounded-full before:bg-primary',
            'transition-[transform,height,opacity] duration-250 ease-[var(--ease-out-craft)]',
            indicator.ready ? 'opacity-100' : 'opacity-0'
          )}
          style={{
            height: `${indicator.height}px`,
            transform: `translate3d(0, ${indicator.top}px, 0)`,
          }}
        />

        <div className="relative z-10 space-y-0.5">
          <div className="px-3 pb-1.5 font-mono text-[10px] font-medium text-tertiary-foreground uppercase tracking-[0.09em]">
            Workspace
          </div>
          {workspaceItems.map(renderItem)}
        </div>

        <div className="relative z-10 space-y-0.5">
          <div className="px-3 pb-1.5 font-mono text-[10px] font-medium text-tertiary-foreground uppercase tracking-[0.09em]">
            Community
          </div>
          {communityItems.map(renderItem)}
        </div>

        <div className="relative z-10 space-y-0.5">
          <div className="px-3 pb-1.5 font-mono text-[10px] font-medium text-tertiary-foreground uppercase tracking-[0.09em]">
            System
          </div>
          {systemItems.map(renderItem)}
        </div>
      </nav>

      {/* Bottom Profile Footer matching Reference */}
      <div className="p-3 border-t border-sidebar-border">
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <button
              type="button"
              className="w-full flex items-center gap-2.5 p-2 rounded-[10px] hover:bg-muted transition-colors cursor-pointer text-left focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              <div className="w-8 h-8 rounded-full bg-indigo-600 text-white flex items-center justify-center font-semibold text-xs shrink-0">
                {initials}
              </div>
              <div className="min-w-0 flex-1 leading-tight">
                <div className="text-[13px] font-semibold text-foreground capitalize truncate">
                  {displayName}
                </div>
                <div className="text-[11px] text-tertiary-foreground">admin</div>
              </div>
              <ChevronsUpDown className="w-3.5 h-3.5 text-tertiary-foreground shrink-0" />
            </button>
          </DropdownMenuTrigger>
          <DropdownMenuContent side="top" align="start" className="w-52">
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
    </div>
  );
};

export const Sidebar: React.FC = () => {
  return (
    <aside className="hidden lg:flex w-[236px] border-r border-sidebar-border flex-col h-screen fixed left-0 top-0 z-30 bg-sidebar">
      <SidebarContent />
    </aside>
  );
};
