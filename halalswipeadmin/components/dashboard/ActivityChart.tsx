'use client';

import React, { useMemo, useState } from 'react';
import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { Card } from '@/components/ui/card';
import { Tabs, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { DashboardStats } from '@/lib/types';

interface ActivityChartProps {
  stats: DashboardStats | null;
  loading?: boolean;
}

type MetricKey = 'members' | 'roadmaps' | 'verifications';

interface TooltipPayloadItem {
  name?: string;
  value?: number;
  color?: string;
}

function CustomChartTooltip({
  active,
  payload,
  label,
}: {
  active?: boolean;
  payload?: TooltipPayloadItem[];
  label?: string;
}) {
  if (!active || !payload || payload.length === 0) return null;

  return (
    <div className="shadcn-overlay px-3.5 py-2.5 text-xs space-y-1.5 min-w-[155px]">
      <div className="font-semibold text-foreground border-b border-border pb-1">{label}</div>
      {payload.map((entry, idx) => (
        <div key={idx} className="flex items-center justify-between gap-4">
          <span className="flex items-center gap-1.5 text-muted-foreground">
            <span
              className="w-2 h-2 rounded-full shrink-0"
              style={{ backgroundColor: entry.color || '#2563EB' }}
            />
            <span>{entry.name}</span>
          </span>
          <span className="font-mono tabular-nums font-semibold text-foreground">
            {entry.value}
          </span>
        </div>
      ))}
    </div>
  );
}

export const ActivityChart: React.FC<ActivityChartProps> = ({ stats, loading }) => {
  const [metric, setMetric] = useState<MetricKey>('members');

  const monthLabel = new Date().toLocaleDateString('en-US', {
    month: 'long',
    year: 'numeric',
  });

  const chartData = useMemo(() => {
    const total = stats?.totalUsers ?? 0;
    const active = stats?.activeMatches ?? 0;
    const pending = stats?.pendingVerifications ?? 0;
    const verified = Math.max(0, total - pending);
    const reports = stats?.pendingReports ?? 0;

    if (metric === 'roadmaps') {
      return [
        { stage: 'Matched', count: total, secondary: active },
        { stage: 'Understand', count: Math.max(active, Math.round(total * 0.85)), secondary: active },
        { stage: 'Intent', count: Math.max(active, Math.round(total * 0.72)), secondary: Math.round(active * 0.9) },
        { stage: 'Talk', count: active, secondary: Math.round(active * 0.8) },
        { stage: 'Wali', count: Math.round(active * 0.75), secondary: Math.round(active * 0.65) },
        { stage: 'Family', count: Math.round(active * 0.55), secondary: Math.round(active * 0.5) },
        { stage: 'Nikah', count: Math.max(0, Math.round(active * 0.35)), secondary: Math.round(active * 0.35) },
      ];
    }

    if (metric === 'verifications') {
      return [
        { stage: 'Submitted', count: total, secondary: verified },
        { stage: 'ID Check', count: Math.max(verified, Math.round(total * 0.92)), secondary: verified },
        { stage: 'Selfie', count: verified, secondary: pending },
        { stage: 'Wali Link', count: stats?.femaleUsers ?? Math.round(verified * 0.5), secondary: pending },
        { stage: 'Approved', count: verified, secondary: reports },
      ];
    }

    return [
      { stage: 'Registered', count: total, secondary: active },
      { stage: 'Brothers', count: stats?.maleUsers ?? 0, secondary: Math.round(active * 0.5) },
      { stage: 'Sisters', count: stats?.femaleUsers ?? 0, secondary: Math.round(active * 0.5) },
      { stage: 'Verified', count: verified, secondary: active },
      { stage: 'Roadmaps', count: active, secondary: reports },
    ];
  }, [stats, metric]);

  return (
    <Card className="p-6 gap-5 h-full">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <div className="font-mono text-[10px] font-medium uppercase tracking-[0.09em] text-tertiary-foreground">
            Performance
          </div>
          <h2 className="text-[16px] font-semibold text-foreground tracking-[-0.015em] mt-1">
            Monthly stats
          </h2>
        </div>

        <div className="flex items-center gap-3">
          <Tabs value={metric} onValueChange={(v) => setMetric(v as MetricKey)}>
            <TabsList className="h-8">
              <TabsTrigger value="members" className="text-[11px] px-2.5">
                Registry
              </TabsTrigger>
              <TabsTrigger value="roadmaps" className="text-[11px] px-2.5">
                Funnel
              </TabsTrigger>
              <TabsTrigger value="verifications" className="text-[11px] px-2.5">
                Safety
              </TabsTrigger>
            </TabsList>
          </Tabs>
          <span className="hidden sm:inline text-xs font-medium text-primary whitespace-nowrap">
            {monthLabel}
          </span>
        </div>
      </div>

      {loading ? (
        <div className="h-[225px] w-full rounded-xl bg-muted animate-pulse" />
      ) : (
        <div className="h-[225px] w-full">
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart
              data={chartData}
              margin={{ top: 10, right: 8, left: -20, bottom: 0 }}
            >
              <defs>
                <linearGradient id="royalBlueFill" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#2563EB" stopOpacity={0.22} />
                  <stop offset="95%" stopColor="#2563EB" stopOpacity={0.01} />
                </linearGradient>
                <linearGradient id="emeraldMintFill" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#10B981" stopOpacity={0.18} />
                  <stop offset="95%" stopColor="#10B981" stopOpacity={0.0} />
                </linearGradient>
              </defs>

              <CartesianGrid
                strokeDasharray="3 3"
                vertical={false}
                stroke="var(--border)"
              />

              <XAxis
                dataKey="stage"
                tickLine={false}
                axisLine={false}
                tick={{ fill: 'var(--tertiary-foreground)', fontSize: 11 }}
                dy={8}
              />

              <YAxis
                allowDecimals={false}
                tickLine={false}
                axisLine={false}
                tick={{ fill: 'var(--tertiary-foreground)', fontSize: 11 }}
              />

              <Tooltip
                cursor={{
                  stroke: '#2563EB',
                  strokeWidth: 1.5,
                  strokeDasharray: '4 4',
                }}
                content={<CustomChartTooltip />}
              />

              <Area
                type="monotone"
                dataKey="count"
                name={metric === 'verifications' ? 'Profiles' : 'Members'}
                stroke="#2563EB"
                strokeWidth={2.5}
                fill="url(#royalBlueFill)"
                animationDuration={550}
                animationEasing="ease-out"
                activeDot={{
                  r: 5.5,
                  fill: '#2563EB',
                  stroke: '#FFFFFF',
                  strokeWidth: 2,
                }}
              />

              <Area
                type="monotone"
                dataKey="secondary"
                name={metric === 'verifications' ? 'Queue / Flags' : 'Active Roadmaps'}
                stroke="#10B981"
                strokeWidth={2}
                strokeDasharray="4 3"
                fill="url(#emeraldMintFill)"
                animationDuration={650}
                animationEasing="ease-out"
                activeDot={{
                  r: 5,
                  fill: '#10B981',
                  stroke: '#FFFFFF',
                  strokeWidth: 2,
                }}
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      )}
    </Card>
  );
};
