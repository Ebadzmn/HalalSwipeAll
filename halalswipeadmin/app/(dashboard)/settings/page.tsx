'use client';

import React from 'react';
import { Card } from '@/components/common/Card';
import { Button } from '@/components/common/Button';
import { Settings, Server, Shield, Key } from 'lucide-react';
import { APP_CONFIG } from '@/lib/constants/config';

export default function SettingsPage() {
  return (
    <div className="space-y-6 max-w-4xl">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-white flex items-center gap-2.5">
          <Settings className="w-6 h-6 text-slate-700 dark:text-slate-300" />
          Platform Settings
        </h1>
        <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
          Backend connection parameters and admin access policies.
        </p>
      </div>

      <Card className="space-y-4">
        <div className="flex items-center gap-3 pb-3 border-b border-slate-100 dark:border-slate-800">
          <Server className="w-5 h-5 text-emerald-600" />
          <h3 className="font-semibold text-slate-900 dark:text-white">API Configuration</h3>
        </div>

        <div className="space-y-4 text-sm">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase tracking-wider mb-1">
              Backend Server Base URL
            </label>
            <input
              type="text"
              readOnly
              value={APP_CONFIG.baseUrl}
              className="w-full px-3.5 py-2 text-sm bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl text-slate-600 dark:text-slate-300 font-mono"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase tracking-wider mb-1">
              API Endpoint URL (v1)
            </label>
            <input
              type="text"
              readOnly
              value={APP_CONFIG.apiUrl}
              className="w-full px-3.5 py-2 text-sm bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl text-slate-600 dark:text-slate-300 font-mono"
            />
          </div>
        </div>
      </Card>

      <Card className="space-y-4">
        <div className="flex items-center gap-3 pb-3 border-b border-slate-100 dark:border-slate-800">
          <Shield className="w-5 h-5 text-emerald-600" />
          <h3 className="font-semibold text-slate-900 dark:text-white">Moderation Rules</h3>
        </div>

        <div className="space-y-3 text-sm">
          <label className="flex items-center gap-3 cursor-pointer">
            <input type="checkbox" defaultChecked className="w-4 h-4 rounded text-emerald-600" />
            <span className="text-slate-700 dark:text-slate-300">
              Enforce Wali mandatory email notification on Stage 5 Roadmap
            </span>
          </label>
          <label className="flex items-center gap-3 cursor-pointer">
            <input type="checkbox" defaultChecked className="w-4 h-4 rounded text-emerald-600" />
            <span className="text-slate-700 dark:text-slate-300">
              Auto-flag messages containing contact numbers outside supervised stages
            </span>
          </label>
        </div>

        <div className="pt-2">
          <Button size="sm">Save Preferences</Button>
        </div>
      </Card>
    </div>
  );
}
