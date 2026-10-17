'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/common/Card';
import { Badge } from '@/components/common/Badge';
import { statService } from '@/lib/services/stat.service';
import { DashboardStats } from '@/lib/types';
import {
  Users,
  Heart,
  ShieldCheck,
  AlertTriangle,
  UserPlus,
  Activity,
  ArrowUpRight,
} from 'lucide-react';
import Link from 'next/link';

export default function OverviewPage() {
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function loadStats() {
      try {
        const data = await statService.getDashboardStats();
        setStats(data);
      } catch (err) {
        console.error('Failed to load stats', err);
      } finally {
        setLoading(false);
      }
    }
    loadStats();
  }, []);

  const statCards = [
    {
      title: 'Total Registered Users',
      value: stats?.totalUsers ?? '—',
      icon: Users,
      trend: '+12% this week',
      color: 'text-blue-500',
      bg: 'bg-blue-500/10',
      href: '/users',
    },
    {
      title: 'Active Matches & Roadmaps',
      value: stats?.activeMatches ?? '—',
      icon: Heart,
      trend: '7 Stages tracking',
      color: 'text-emerald-500',
      bg: 'bg-emerald-500/10',
      href: '/users',
    },
    {
      title: 'Pending Verifications',
      value: stats?.pendingVerifications ?? '—',
      icon: ShieldCheck,
      trend: 'Selfie approval queue',
      color: 'text-amber-500',
      bg: 'bg-amber-500/10',
      href: '/verifications',
    },
    {
      title: 'Open Safety Reports',
      value: stats?.pendingReports ?? '—',
      icon: AlertTriangle,
      trend: 'Needs admin review',
      color: 'text-rose-500',
      bg: 'bg-rose-500/10',
      href: '/reports',
    },
  ];

  return (
    <div className="space-y-8 animate-in fade-in duration-300">
      {/* Title Header */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-white">
            Dashboard Overview
          </h1>
          <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
            Real-time platform activity and moderation summary for HalalSwipe.
          </p>
        </div>

        <div className="flex items-center gap-3">
          <Link
            href="/verifications"
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-semibold bg-emerald-600 hover:bg-emerald-700 text-white shadow-sm transition-colors"
          >
            <ShieldCheck className="w-4 h-4" />
            Review Verifications ({stats?.pendingVerifications || 0})
          </Link>
        </div>
      </div>

      {/* KPI Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
        {statCards.map((card) => {
          const Icon = card.icon;
          return (
            <Card key={card.title} hoverable className="relative overflow-hidden">
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wider">
                  {card.title}
                </span>
                <div className={`p-2.5 rounded-xl ${card.bg} ${card.color}`}>
                  <Icon className="w-5 h-5" />
                </div>
              </div>

              <div className="mt-4 flex items-baseline justify-between">
                <span className="text-3xl font-bold tracking-tight text-slate-900 dark:text-white">
                  {loading ? '...' : card.value}
                </span>
                <Link
                  href={card.href}
                  className="text-xs font-medium text-slate-400 hover:text-emerald-600 flex items-center gap-0.5"
                >
                  View <ArrowUpRight className="w-3.5 h-3.5" />
                </Link>
              </div>

              <div className="mt-3 pt-3 border-t border-slate-100 dark:border-slate-800 text-xs text-slate-500 dark:text-slate-400 flex items-center justify-between">
                <span>{card.trend}</span>
                <Activity className="w-3.5 h-3.5 text-slate-400" />
              </div>
            </Card>
          );
        })}
      </div>

      {/* Gender & Demographics Breakdown */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <Card className="lg:col-span-2">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h2 className="text-base font-semibold text-slate-900 dark:text-white">
                Platform Demographics
              </h2>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                Gender balance and wali involvement status
              </p>
            </div>
            <Badge variant="success">Balanced Community</Badge>
          </div>

          <div className="grid grid-cols-2 gap-4 mt-6">
            <div className="p-4 rounded-xl bg-blue-50/50 dark:bg-blue-950/20 border border-blue-100 dark:border-blue-900/40">
              <div className="text-xs font-medium text-blue-600 dark:text-blue-400">
                Brothers (Male)
              </div>
              <div className="text-2xl font-bold text-slate-900 dark:text-white mt-1">
                {stats?.maleUsers || 0}
              </div>
              <div className="text-[11px] text-slate-500 mt-1">
                {stats?.totalUsers
                  ? Math.round(((stats.maleUsers || 0) / stats.totalUsers) * 100)
                  : 0}
                % of total profiles
              </div>
            </div>

            <div className="p-4 rounded-xl bg-purple-50/50 dark:bg-purple-950/20 border border-purple-100 dark:border-purple-900/40">
              <div className="text-xs font-medium text-purple-600 dark:text-purple-400">
                Sisters (Female)
              </div>
              <div className="text-2xl font-bold text-slate-900 dark:text-white mt-1">
                {stats?.femaleUsers || 0}
              </div>
              <div className="text-[11px] text-slate-500 mt-1">
                {stats?.totalUsers
                  ? Math.round(((stats.femaleUsers || 0) / stats.totalUsers) * 100)
                  : 0}
                % with Wali protection
              </div>
            </div>
          </div>
        </Card>

        {/* Quick Admin Actions */}
        <Card>
          <h2 className="text-base font-semibold text-slate-900 dark:text-white mb-2">
            Quick Actions
          </h2>
          <p className="text-xs text-slate-500 dark:text-slate-400 mb-4">
            Common moderation tasks
          </p>

          <div className="space-y-2.5">
            <Link
              href="/verifications"
              className="flex items-center justify-between p-3 rounded-xl border border-slate-100 dark:border-slate-800 hover:bg-slate-50 dark:hover:bg-slate-800/60 transition-colors text-sm"
            >
              <div className="flex items-center gap-3">
                <ShieldCheck className="w-4 h-4 text-emerald-500" />
                <span className="font-medium text-slate-700 dark:text-slate-200">
                  Verify Selfie Submissions
                </span>
              </div>
              <span className="text-xs bg-emerald-100 dark:bg-emerald-950 text-emerald-700 dark:text-emerald-300 font-bold px-2 py-0.5 rounded-full">
                {stats?.pendingVerifications || 0}
              </span>
            </Link>

            <Link
              href="/reports"
              className="flex items-center justify-between p-3 rounded-xl border border-slate-100 dark:border-slate-800 hover:bg-slate-50 dark:hover:bg-slate-800/60 transition-colors text-sm"
            >
              <div className="flex items-center gap-3">
                <AlertTriangle className="w-4 h-4 text-rose-500" />
                <span className="font-medium text-slate-700 dark:text-slate-200">
                  Handle Safety Flags
                </span>
              </div>
              <span className="text-xs bg-rose-100 dark:bg-rose-950 text-rose-700 dark:text-rose-300 font-bold px-2 py-0.5 rounded-full">
                {stats?.pendingReports || 0}
              </span>
            </Link>

            <Link
              href="/ummah"
              className="flex items-center justify-between p-3 rounded-xl border border-slate-100 dark:border-slate-800 hover:bg-slate-50 dark:hover:bg-slate-800/60 transition-colors text-sm"
            >
              <div className="flex items-center gap-3">
                <Users className="w-4 h-4 text-blue-500" />
                <span className="font-medium text-slate-700 dark:text-slate-200">
                  Ummah Community Moderation
                </span>
              </div>
              <ArrowUpRight className="w-4 h-4 text-slate-400" />
            </Link>
          </div>
        </Card>
      </div>
    </div>
  );
}
