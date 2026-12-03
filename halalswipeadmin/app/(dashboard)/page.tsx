'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { Card } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { ActivityChart } from '@/components/dashboard/ActivityChart';
import { statService } from '@/lib/services/stat.service';
import { authService } from '@/lib/services/auth.service';
import { DashboardStats } from '@/lib/types';
import {
  Eye,
  HeartHandshake,
  ShieldCheck,
  BarChart3,
  Download,
  Plus,
  ArrowRight,
  CheckCircle2,
  Circle,
  AlertTriangle,
} from 'lucide-react';

function DonutRing({
  percentage,
  color,
  title,
  subtitle,
  animate,
}: {
  percentage: number;
  color: string;
  title: string;
  subtitle: string;
  animate: boolean;
}) {
  const size = 66;
  const strokeWidth = 5;
  const radius = (size - strokeWidth) / 2;
  const circumference = 2 * Math.PI * radius;
  const clamped = Math.max(0, Math.min(100, percentage));
  const offset = circumference - (animate ? clamped / 100 : 0) * circumference;

  return (
    <div className="group flex items-center gap-4 cursor-default">
      <div className="relative w-[66px] h-[66px] shrink-0 transition-transform duration-200 ease-[var(--ease-out-craft)] group-hover:scale-105">
        <svg width={size} height={size} className="-rotate-90">
          <circle
            cx={size / 2}
            cy={size / 2}
            r={radius}
            fill="none"
            stroke="var(--border)"
            strokeWidth={strokeWidth}
          />
          <circle
            cx={size / 2}
            cy={size / 2}
            r={radius}
            fill="none"
            stroke={color}
            strokeWidth={strokeWidth}
            strokeLinecap="round"
            strokeDasharray={circumference}
            strokeDashoffset={offset}
            className="transition-[stroke-dashoffset] duration-700 ease-[var(--ease-out-craft)]"
          />
        </svg>
        <span className="absolute inset-0 flex items-center justify-center font-mono text-[13px] font-bold tabular-nums text-foreground">
          {clamped}%
        </span>
      </div>

      <div className="min-w-0">
        <div className="text-[13.5px] font-semibold text-foreground leading-tight">{title}</div>
        <div className="text-xs text-tertiary-foreground mt-0.5">{subtitle}</div>
      </div>
    </div>
  );
}

export default function OverviewPage() {
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [animate, setAnimate] = useState(false);
  const [adminName, setAdminName] = useState('Admin');

  useEffect(() => {
    const user = authService.getCurrentUser();
    if (user?.email) {
      const raw = user.email.split('@')[0];
      setAdminName(raw.charAt(0).toUpperCase() + raw.slice(1));
    }

    let active = true;
    async function loadStats() {
      try {
        const data = await statService.getDashboardStats();
        if (active) {
          setStats(data);
          requestAnimationFrame(() => setAnimate(true));
        }
      } catch {
        if (active) setError('Unable to load live platform statistics.');
      } finally {
        if (active) setLoading(false);
      }
    }
    loadStats();
    return () => {
      active = false;
    };
  }, []);

  const totalUsers = stats?.totalUsers ?? 0;
  const maleUsers = stats?.maleUsers ?? 0;
  const femaleUsers = stats?.femaleUsers ?? 0;
  const pendingVerifications = stats?.pendingVerifications ?? 0;
  const pendingReports = stats?.pendingReports ?? 0;
  const activeMatches = stats?.activeMatches ?? 0;
  const verifiedUsers = Math.max(0, totalUsers - pendingVerifications);

  const malePct = totalUsers > 0 ? Math.round((maleUsers / totalUsers) * 100) : 0;
  const femalePct = totalUsers > 0 ? Math.max(0, 100 - malePct) : 0;
  const verifiedPct = totalUsers > 0 ? Math.min(100, Math.round((verifiedUsers / totalUsers) * 100)) : 0;
  const roadmapPct = totalUsers > 0 ? Math.min(100, Math.round((activeMatches / totalUsers) * 100)) : 0;
  const flagPct = totalUsers > 0 ? Math.min(100, Math.round((pendingReports / totalUsers) * 100)) : 0;

  const todayFormatted = new Date()
    .toLocaleDateString('en-US', {
      weekday: 'long',
      month: 'long',
      day: '2-digit',
      year: 'numeric',
    })
    .toUpperCase()
    .replace(/,/g, ' ·');

  const handleExport = () => {
    const payload = {
      exportedAt: new Date().toISOString(),
      stats: stats || {},
    };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'halalswipe-dashboard-summary.json';
    a.click();
    URL.revokeObjectURL(url);
  };

  const kpiCards = [
    {
      label: 'Total members',
      value: totalUsers,
      unit: '',
      pill: `${verifiedPct}% verified`,
      pillClass: 'bg-emerald-50 text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300',
      icon: Eye,
      iconClass: 'bg-emerald-50 text-emerald-600 dark:bg-emerald-950/60 dark:text-emerald-400',
      washClass: 'kpi-wash-mint',
      footerPrefix: '↗',
      footerColor: 'text-emerald-600',
      footerText: 'verified',
      footerStrong: `${verifiedUsers}`,
      footerTail: 'live profiles',
      href: '/users',
    },
    {
      label: 'Active roadmaps',
      value: activeMatches,
      unit: '',
      pill: `${roadmapPct}% rate`,
      pillClass: 'bg-rose-50 text-rose-600 dark:bg-rose-950/60 dark:text-rose-300',
      icon: HeartHandshake,
      iconClass: 'bg-rose-50 text-rose-500 dark:bg-rose-950/60 dark:text-rose-400',
      washClass: 'kpi-wash-rose',
      footerPrefix: '↗',
      footerColor: 'text-rose-500',
      footerText: 'across',
      footerStrong: '7 stages',
      footerTail: 'courtship',
      href: '/users',
    },
    {
      label: 'Pending verifications',
      value: pendingVerifications,
      unit: '',
      pill: pendingVerifications > 0 ? 'action needed' : 'clear',
      pillClass: 'bg-violet-50 text-violet-700 dark:bg-violet-950/60 dark:text-violet-300',
      icon: ShieldCheck,
      iconClass: 'bg-violet-50 text-violet-600 dark:bg-violet-950/60 dark:text-violet-400',
      washClass: 'kpi-wash-violet',
      footerPrefix: '—',
      footerColor: 'text-violet-600',
      footerText: 'queue at',
      footerStrong: `${pendingVerifications}`,
      footerTail: 'ID checks',
      href: '/verifications',
    },
    {
      label: 'Safety flags',
      value: pendingReports,
      unit: '',
      pill: pendingReports > 0 ? `${flagPct}% flagged` : 'steady',
      pillClass: 'bg-sky-50 text-sky-700 dark:bg-sky-950/60 dark:text-sky-300',
      icon: BarChart3,
      iconClass: 'bg-sky-50 text-sky-600 dark:bg-sky-950/60 dark:text-sky-400',
      washClass: 'kpi-wash-sky',
      footerPrefix: '—',
      footerColor: 'text-sky-600',
      footerText: 'status',
      footerStrong: pendingReports > 0 ? 'open' : 'clean',
      footerTail: 'moderation',
      href: '/reports',
    },
  ];

  const breakdownCols = [
    { label: 'Brothers', value: maleUsers, pct: malePct, color: '#8B5CF6' },
    { label: 'Sisters', value: femaleUsers, pct: femalePct, color: '#10B981' },
    { label: 'Verified profiles', value: verifiedUsers, pct: verifiedPct, color: '#0EA5E9' },
    { label: 'Active roadmaps', value: activeMatches, pct: roadmapPct, color: '#64748B' },
  ];

  const todoQueue = [
    {
      title: 'Review live selfie & ID submissions',
      meta: pendingVerifications > 0 ? `${pendingVerifications} pending` : 'All caught up',
      done: pendingVerifications === 0,
      href: '/verifications',
      urgent: pendingVerifications > 0,
    },
    {
      title: 'Adjudicate open safety reports',
      meta: pendingReports > 0 ? `${pendingReports} open flag${pendingReports > 1 ? 's' : ''}` : 'Zero flags',
      done: pendingReports === 0,
      href: '/reports',
      urgent: pendingReports > 0,
    },
    {
      title: 'Inspect Wali guardianship directory',
      meta: `${totalUsers} members`,
      done: false,
      href: '/users',
      urgent: false,
    },
    {
      title: 'Moderate Ummah community discussions',
      meta: 'Community hub',
      done: false,
      href: '/ummah',
      urgent: false,
    },
  ];

  return (
    <div className="space-y-6">
      {/* Hero Greeting Header matching Adminator */}
      <div className="flex flex-col md:flex-row md:items-end justify-between gap-4">
        <div className="max-w-xl">
          <div className="font-mono text-[10.5px] font-medium tracking-[0.11em] uppercase text-tertiary-foreground">
            {todayFormatted}
          </div>
          <h1 className="text-[28px] sm:text-[30px] leading-[1.18] font-bold tracking-[-0.03em] text-foreground mt-1.5">
            Welcome back, <span className="text-primary">{adminName}</span>
          </h1>
          <p className="text-[13.5px] text-muted-foreground mt-2 leading-relaxed">
            Identity verification stands at{' '}
            <span className="font-semibold text-success">{verifiedPct}%</span> across{' '}
            {totalUsers} registered profiles, with {activeMatches} active Nikah roadmaps and{' '}
            {pendingReports} safety flag{pendingReports === 1 ? '' : 's'} queued for review.
          </p>
        </div>

        <div className="flex items-center gap-2.5 shrink-0">
          <Button variant="outline" size="default" onClick={handleExport} className="bg-card">
            <Download className="w-3.5 h-3.5" />
            <span>Export</span>
          </Button>
          <Button asChild variant="default" size="default">
            <Link href="/verifications">
              <Plus className="w-4 h-4" />
              <span>Review queue</span>
            </Link>
          </Button>
        </div>
      </div>

      {error && (
        <div
          role="alert"
          className="p-3.5 rounded-xl bg-destructive-soft border border-destructive-border text-destructive text-xs font-medium flex items-center gap-2"
        >
          <AlertTriangle className="w-4 h-4 shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {/* 4 Signature Pastel-Corner-Washed KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        {kpiCards.map((card) => {
          const Icon = card.icon;
          return (
            <Link
              key={card.label}
              href={card.href}
              className={`group shadcn-card shadcn-card-interactive ${card.washClass} p-5 flex flex-col justify-between gap-4 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring`}
            >
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2.5 min-w-0">
                  <span
                    className={`w-7 h-7 rounded-lg flex items-center justify-center shrink-0 transition-transform duration-200 ease-[var(--ease-out-craft)] group-hover:scale-105 ${card.iconClass}`}
                  >
                    <Icon className="w-3.5 h-3.5" />
                  </span>
                  <span className="text-[13px] font-medium text-muted-foreground truncate">
                    {card.label}
                  </span>
                </div>
                <span
                  className={`font-mono text-[10px] font-semibold px-2 py-0.5 rounded-full whitespace-nowrap ${card.pillClass}`}
                >
                  {card.pill}
                </span>
              </div>

              <div>
                {loading ? (
                  <div className="h-9 w-20 rounded-lg bg-muted animate-pulse" />
                ) : (
                  <div className="flex items-baseline gap-1">
                    <span className="text-[32px] leading-none font-bold tracking-[-0.03em] tabular-nums text-foreground transition-transform duration-200 origin-left group-hover:scale-[1.03]">
                      {card.value}
                    </span>
                    {card.unit && (
                      <span className="text-lg font-semibold text-tertiary-foreground">
                        {card.unit}
                      </span>
                    )}
                  </div>
                )}
              </div>

              <div className="font-mono text-[11px] text-tertiary-foreground flex items-center gap-1.5 truncate">
                <span className={card.footerColor}>{card.footerPrefix}</span>
                <span>{card.footerText}</span>
                <span className="font-semibold text-foreground">{card.footerStrong}</span>
                <span>· {card.footerTail}</span>
              </div>
            </Link>
          );
        })}
      </div>

      {/* Middle Full-Width Two-Tier Breakdown Card (matching "GEOGRAPHY / Site visits") */}
      <Card className="p-6 gap-6">
        <div className="flex items-start justify-between gap-4">
          <div>
            <div className="font-mono text-[10px] font-medium uppercase tracking-[0.09em] text-tertiary-foreground">
              Community
            </div>
            <h2 className="text-[16px] font-semibold text-foreground tracking-[-0.015em] mt-1">
              Platform breakdown
            </h2>
          </div>

          <Link
            href="/users"
            className="text-xs font-medium text-primary hover:underline inline-flex items-center gap-1 group"
          >
            <span>View directory</span>
            <ArrowRight className="w-3.5 h-3.5 transition-transform group-hover:translate-x-0.5" />
          </Link>
        </div>

        {/* Row 1: 4-Column Metrics with Thin Colored Progress Bars */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
          {breakdownCols.map((col) => (
            <div key={col.label} className="group space-y-2.5">
              <div className="flex items-center gap-2 text-xs text-muted-foreground">
                <span
                  className="w-2 h-2 rounded-full shrink-0"
                  style={{ backgroundColor: col.color }}
                />
                <span>{col.label}</span>
              </div>

              <div className="flex items-baseline gap-2">
                <span className="text-[22px] leading-none font-bold tracking-[-0.025em] tabular-nums text-foreground">
                  {loading ? '–' : col.value}
                </span>
                <span className="font-mono text-[11px] text-tertiary-foreground tabular-nums">
                  {loading ? '' : `${col.pct}%`}
                </span>
              </div>

              <div className="h-[3.5px] w-full rounded-full bg-border overflow-hidden">
                <div
                  className="h-full rounded-full progress-sheen origin-left transition-transform duration-600 ease-[var(--ease-out-craft)]"
                  style={{
                    backgroundColor: col.color,
                    transform: `scaleX(${animate && !loading ? col.pct / 100 : 0})`,
                  }}
                />
              </div>
            </div>
          ))}
        </div>

        {/* Divider */}
        <div className="border-t border-border" />

        {/* Row 2: 3-Column Animated Circular Donut Progress Rings */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <DonutRing
            percentage={loading ? 0 : verifiedPct}
            color="#EF4444"
            title="Verified rate"
            subtitle="approved identities"
            animate={animate && !loading}
          />
          <DonutRing
            percentage={loading ? 0 : roadmapPct}
            color="#0EA5E9"
            title="Roadmap rate"
            subtitle="active 7-stage courtship"
            animate={animate && !loading}
          />
          <DonutRing
            percentage={loading ? 0 : femalePct}
            color="#F59E0B"
            title="Wali coverage"
            subtitle="protected sister profiles"
            animate={animate && !loading}
          />
        </div>
      </Card>

      {/* Bottom 2-Column Split: PERFORMANCE Chart + MODERATION Action Queue */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">
        <div className="lg:col-span-7">
          <ActivityChart stats={stats} loading={loading} />
        </div>

        <Card className="lg:col-span-5 p-6 gap-4">
          <div className="flex items-start justify-between gap-3">
            <div>
              <div className="font-mono text-[10px] font-medium uppercase tracking-[0.09em] text-tertiary-foreground">
                Moderation
              </div>
              <h2 className="text-[16px] font-semibold text-foreground tracking-[-0.015em] mt-1">
                Action queue
              </h2>
            </div>

            <Link
              href="/reports"
              className="text-xs font-medium text-primary hover:underline inline-flex items-center gap-0.5"
            >
              <span>Review all</span>
              <Plus className="w-3.5 h-3.5" />
            </Link>
          </div>

          <div className="divide-y divide-border">
            {todoQueue.map((item) => (
              <Link
                key={item.title}
                href={item.href}
                className="group py-3.5 first:pt-1 last:pb-0 flex items-center justify-between gap-3 hover:translate-x-0.5 transition-transform duration-150"
              >
                <div className="flex items-center gap-3 min-w-0">
                  {item.done ? (
                    <CheckCircle2 className="w-4 h-4 text-success shrink-0" />
                  ) : (
                    <Circle
                      className={`w-4 h-4 shrink-0 ${
                        item.urgent ? 'text-primary' : 'text-tertiary-foreground'
                      }`}
                    />
                  )}
                  <span
                    className={`text-[13px] truncate ${
                      item.done
                        ? 'text-muted-foreground line-through'
                        : 'text-foreground font-medium group-hover:text-primary transition-colors'
                    }`}
                  >
                    {item.title}
                  </span>
                </div>

                <span
                  className={`font-mono text-[11px] px-2 py-0.5 rounded-full shrink-0 ${
                    item.urgent
                      ? 'bg-destructive-soft text-destructive font-semibold'
                      : item.done
                        ? 'bg-success-soft text-success'
                        : 'bg-muted text-muted-foreground'
                  }`}
                >
                  {item.meta}
                </span>
              </Link>
            ))}
          </div>
        </Card>
      </div>
    </div>
  );
}
