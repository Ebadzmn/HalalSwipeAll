'use client';

import React, { useState } from 'react';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Switch } from '@/components/ui/switch';
import { Server, Shield, Copy, Check } from 'lucide-react';
import { APP_CONFIG } from '@/lib/constants/config';

export default function SettingsPage() {
  const [waliMandatory, setWaliMandatory] = useState(true);
  const [autoFlagContacts, setAutoFlagContacts] = useState(true);
  const [copiedField, setCopiedField] = useState<'base' | 'api' | null>(null);
  const [saved, setSaved] = useState(false);

  const copyValue = async (val: string, field: 'base' | 'api') => {
    try {
      await navigator.clipboard.writeText(val);
      setCopiedField(field);
      setTimeout(() => setCopiedField(null), 1800);
    } catch {}
  };

  const handleSave = () => {
    setSaved(true);
    setTimeout(() => setSaved(false), 2200);
  };

  return (
    <div className="space-y-6 max-w-3xl">
      <div>
        <div className="text-[11px] font-semibold uppercase tracking-[0.08em] text-primary">
          Platform Configuration
        </div>
        <h1 className="font-display text-[26px] leading-[1.2] font-semibold tracking-[-0.02em] text-foreground mt-1">
          Governance Settings
        </h1>
        <p className="text-sm text-muted-foreground mt-1">
          Backend connection parameters and Wali supervision safeguards.
        </p>
      </div>

      <Card className="p-6">
        <CardHeader className="flex-row items-center gap-2.5 pb-4 border-b border-border">
          <div className="w-8 h-8 rounded-md bg-primary-soft border border-primary-border text-primary flex items-center justify-center shrink-0">
            <Server className="w-4 h-4" />
          </div>
          <div>
            <CardTitle className="text-base">API Configuration</CardTitle>
            <CardDescription>Live HalalSwipe backend bindings</CardDescription>
          </div>
        </CardHeader>

        <CardContent className="space-y-4">
          <div className="space-y-1.5">
            <Label htmlFor="base-url-input">Backend Server Base URL</Label>
            <div className="flex items-center gap-2">
              <Input
                id="base-url-input"
                type="text"
                readOnly
                value={APP_CONFIG.baseUrl}
                className="font-mono text-xs text-muted-foreground"
              />
              <Button
                type="button"
                size="sm"
                variant="outline"
                onClick={() => copyValue(APP_CONFIG.baseUrl, 'base')}
              >
                {copiedField === 'base' ? (
                  <>
                    <Check className="w-3.5 h-3.5 text-primary" />
                    <span>Copied</span>
                  </>
                ) : (
                  <>
                    <Copy className="w-3.5 h-3.5" />
                    <span>Copy</span>
                  </>
                )}
              </Button>
            </div>
          </div>

          <div className="space-y-1.5">
            <Label htmlFor="api-url-input">REST API Endpoint (v1)</Label>
            <div className="flex items-center gap-2">
              <Input
                id="api-url-input"
                type="text"
                readOnly
                value={APP_CONFIG.apiUrl}
                className="font-mono text-xs text-muted-foreground"
              />
              <Button
                type="button"
                size="sm"
                variant="outline"
                onClick={() => copyValue(APP_CONFIG.apiUrl, 'api')}
              >
                {copiedField === 'api' ? (
                  <>
                    <Check className="w-3.5 h-3.5 text-primary" />
                    <span>Copied</span>
                  </>
                ) : (
                  <>
                    <Copy className="w-3.5 h-3.5" />
                    <span>Copy</span>
                  </>
                )}
              </Button>
            </div>
          </div>
        </CardContent>
      </Card>

      <Card className="p-6">
        <CardHeader className="flex-row items-center gap-2.5 pb-4 border-b border-border">
          <div className="w-8 h-8 rounded-md bg-primary-soft border border-primary-border text-primary flex items-center justify-center shrink-0">
            <Shield className="w-4 h-4" />
          </div>
          <div>
            <CardTitle className="text-base">Moderation & Wali Rules</CardTitle>
            <CardDescription>Automated guardrails for Nikah Roadmap stages</CardDescription>
          </div>
        </CardHeader>

        <CardContent className="divide-y divide-border">
          <div className="py-3.5 first:pt-0 flex items-start justify-between gap-6">
            <div className="space-y-1">
              <Label htmlFor="wali-stage5-switch" className="text-sm cursor-pointer">
                Enforce Wali mandatory notification on Stage 5 Roadmap
              </Label>
              <p className="text-xs text-muted-foreground">
                Automatically alert the registered family guardian before unsupervised video introductions unlock.
              </p>
            </div>
            <Switch
              id="wali-stage5-switch"
              checked={waliMandatory}
              onCheckedChange={setWaliMandatory}
            />
          </div>

          <div className="py-3.5 last:pb-0 flex items-start justify-between gap-6">
            <div className="space-y-1">
              <Label htmlFor="contact-flag-switch" className="text-sm cursor-pointer">
                Auto-flag messages containing external phone numbers
              </Label>
              <p className="text-xs text-muted-foreground">
                Queue messages sharing external contact numbers prior to supervised intent confirmation.
              </p>
            </div>
            <Switch
              id="contact-flag-switch"
              checked={autoFlagContacts}
              onCheckedChange={setAutoFlagContacts}
            />
          </div>
        </CardContent>

        <div className="pt-3 border-t border-border flex items-center justify-between">
          <span className="text-xs text-primary font-semibold">
            {saved ? 'Preferences saved.' : ''}
          </span>
          <Button size="sm" onClick={handleSave}>
            Save Preferences
          </Button>
        </div>
      </Card>
    </div>
  );
}
