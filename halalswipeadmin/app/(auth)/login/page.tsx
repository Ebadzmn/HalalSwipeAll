'use client';

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { HeartHandshake, Lock, Mail, AlertCircle, Eye, EyeOff, KeyRound } from 'lucide-react';
import { authService } from '@/lib/services/auth.service';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { ThemeToggle } from '@/components/theme-toggle';

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState('admin@halalswipe.com');
  const [password, setPassword] = useState('HalalPassword123!');
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);
    try {
      await authService.login(email.trim(), password);
      router.push('/');
    } catch (err: any) {
      setError(
        err.response?.data?.message ||
          err.message ||
          'Invalid admin credentials. Please verify your email and password.'
      );
    } finally {
      setLoading(false);
    }
  };

  const handleQuickFill = () => {
    setEmail('admin@halalswipe.com');
    setPassword('HalalPassword123!');
    setError(null);
  };

  return (
    <div className="min-h-screen bg-background text-foreground flex flex-col justify-center items-center p-4 relative">
      <div className="absolute top-4 right-4">
        <ThemeToggle />
      </div>

      <div className="w-full max-w-[420px] space-y-6">
        <div className="text-center space-y-2.5">
          <div className="w-11 h-11 rounded-xl bg-primary text-primary-foreground flex items-center justify-center mx-auto font-bold text-lg shadow-[0_4px_14px_rgba(37,99,235,0.32),inset_0_1px_0_rgba(255,255,255,0.25)]">
            H
          </div>
          <div>
            <h1 className="text-[26px] font-bold tracking-[-0.03em] text-foreground">
              HalalSwipe <span className="text-primary">Admin</span>
            </h1>
            <p className="text-xs text-muted-foreground mt-1">
              Sign in to adjudicate identity verifications, Wali guardianship, and safety reports.
            </p>
          </div>
        </div>

        <Card className="p-6 sm:p-7 gap-5 border-t-2 border-t-primary">
          <button
            type="button"
            onClick={handleQuickFill}
            className="w-full text-left p-3 rounded-lg bg-primary-soft hover:bg-accent border border-primary-border transition-colors flex items-start gap-2.5 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            <KeyRound className="w-4 h-4 text-primary shrink-0 mt-0.5" />
            <div className="min-w-0">
              <span className="text-xs font-semibold text-accent-foreground block">
                Auto-fill Default Admin Credentials
              </span>
              <span className="text-[11px] text-muted-foreground font-mono block mt-0.5 truncate">
                admin@halalswipe.com · HalalPassword123!
              </span>
            </div>
          </button>

          {error && (
            <div
              role="alert"
              className="p-3 rounded-lg bg-destructive-soft border border-destructive-border text-destructive text-xs flex items-start gap-2"
            >
              <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
              <span>{error}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-1.5">
              <Label htmlFor="admin-email">Admin Email</Label>
              <div className="relative">
                <Mail className="w-4 h-4 absolute left-3 top-1/2 -translate-y-1/2 text-tertiary-foreground pointer-events-none" />
                <Input
                  id="admin-email"
                  type="email"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="admin@halalswipe.com"
                  className="h-10 pl-9.5"
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="admin-password">Password</Label>
              <div className="relative">
                <Lock className="w-4 h-4 absolute left-3 top-1/2 -translate-y-1/2 text-tertiary-foreground pointer-events-none" />
                <Input
                  id="admin-password"
                  type={showPassword ? 'text' : 'password'}
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="h-10 pl-9.5 pr-10 font-mono"
                />
                <button
                  type="button"
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-1.5 top-1/2 -translate-y-1/2 w-8 h-8 inline-flex items-center justify-center rounded-md text-muted-foreground hover:text-foreground transition-colors cursor-pointer"
                >
                  {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>
            </div>

            <Button type="submit" size="lg" isLoading={loading} className="w-full mt-1">
              Sign In to Dashboard
            </Button>
          </form>
        </Card>

        <p className="text-center text-[11px] text-tertiary-foreground">
          HalalSwipe Security & Identity Governance
        </p>
      </div>
    </div>
  );
}
