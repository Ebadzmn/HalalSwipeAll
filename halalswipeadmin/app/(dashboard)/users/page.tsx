'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Avatar, AvatarFallback } from '@/components/ui/avatar';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { userService } from '@/lib/services/user.service';
import { User, Profile, Gender } from '@/lib/types';
import { Search, Eye, CheckCircle2, Trash2, AlertTriangle, CheckCircle } from 'lucide-react';

function computeAge(dob?: string): number | null {
  if (!dob) return null;
  const parsed = new Date(dob);
  if (Number.isNaN(parsed.getTime())) return null;
  const now = new Date();
  let age = now.getFullYear() - parsed.getFullYear();
  const m = now.getMonth() - parsed.getMonth();
  if (m < 0 || (m === 0 && now.getDate() < parsed.getDate())) age--;
  return age > 0 && age < 110 ? age : null;
}

function formatLocation(profile?: Profile & { location?: string }): string {
  if (!profile) return 'Unlisted';
  if (profile.city && profile.city !== 'Not Set') {
    return profile.country && profile.country !== 'Not Set'
      ? `${profile.city}, ${profile.country}`
      : profile.city;
  }
  if (profile.location && profile.location.trim().length > 0) {
    return profile.location;
  }
  return 'Unlisted';
}

export default function UsersPage() {
  const [users, setUsers] = useState<(User & { profile?: Profile })[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [genderFilter, setGenderFilter] = useState<Gender | 'ALL'>('ALL');
  const [selectedUser, setSelectedUser] = useState<(User & { profile?: Profile }) | null>(null);
  const [userToDelete, setUserToDelete] = useState<(User & { profile?: Profile }) | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);
  const [notification, setNotification] = useState<{
    type: 'success' | 'error';
    message: string;
  } | null>(null);

  useEffect(() => {
    async function fetchUsers() {
      setLoading(true);
      try {
        const res = await userService.getUsers({
          search: search || undefined,
          gender: genderFilter !== 'ALL' ? genderFilter : undefined,
        });
        setUsers(res.users);
      } catch (err) {
        console.error(err);
      } finally {
        setLoading(false);
      }
    }
    fetchUsers();
  }, [search, genderFilter]);

  const confirmDeleteUser = async () => {
    if (!userToDelete) return;
    const target = userToDelete;
    setIsDeleting(true);
    try {
      await userService.deleteUser(target._id);
      setUsers((prev) => prev.filter((u) => u._id !== target._id));
      if (selectedUser?._id === target._id) setSelectedUser(null);
      setUserToDelete(null);
      const name = target.profile?.fullName || target.email;
      setNotification({
        type: 'success',
        message: `Member "${name}" and associated records deleted.`,
      });
      setTimeout(() => setNotification(null), 4000);
    } catch (err: any) {
      setNotification({
        type: 'error',
        message: err.response?.data?.message || err.message || 'Failed to delete member',
      });
      setTimeout(() => setNotification(null), 5000);
    } finally {
      setIsDeleting(false);
    }
  };

  const handleVerifySelfie = async (userId: string, status: boolean) => {
    try {
      await userService.verifySelfie(userId, status);
      setUsers((prev) =>
        prev.map((u) =>
          u._id === userId
            ? { ...u, profile: u.profile ? { ...u.profile, isSelfieVerified: status } : undefined }
            : u
        )
      );
      if (selectedUser?._id === userId) {
        setSelectedUser((prev) =>
          prev && prev.profile
            ? { ...prev, profile: { ...prev.profile, isSelfieVerified: status } }
            : prev
        );
      }
    } catch {
      setNotification({ type: 'error', message: 'Failed to update verification status.' });
      setTimeout(() => setNotification(null), 3500);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
        <div>
          <div className="text-[11px] font-semibold uppercase tracking-[0.08em] text-primary">
            Member Directory
          </div>
          <h1 className="font-display text-[26px] leading-[1.2] font-semibold tracking-[-0.02em] text-foreground mt-1">
            Members & Wali Supervision
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Manage profiles, verification status, and Wali guardian contacts.
          </p>
        </div>

        <Badge variant="secondary" className="font-mono tabular-nums self-start sm:self-auto">
          {loading ? 'Loading…' : `${users.length} records`}
        </Badge>
      </div>

      {/* Filter Bar */}
      <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3">
        <div className="relative flex-1">
          <Search className="w-3.5 h-3.5 absolute left-3 top-1/2 -translate-y-1/2 text-tertiary-foreground pointer-events-none" />
          <Input
            type="text"
            aria-label="Search members"
            placeholder="Search by full name, email, or city…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="pl-8.5 text-xs"
          />
        </div>

        <div className="w-full sm:w-[190px]">
          <Select value={genderFilter} onValueChange={(v) => setGenderFilter(v as any)}>
            <SelectTrigger aria-label="Filter by gender">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">All Members</SelectItem>
              <SelectItem value="MALE">Brothers (Male)</SelectItem>
              <SelectItem value="FEMALE">Sisters (Female)</SelectItem>
            </SelectContent>
          </Select>
        </div>
      </div>

      {/* shadcn/ui Table */}
      <Card className="overflow-hidden p-0">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Member</TableHead>
              <TableHead>Gender & Age</TableHead>
              <TableHead>Location</TableHead>
              <TableHead>Verification</TableHead>
              <TableHead>Wali Guardian</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {loading ? (
              <TableRow>
                <TableCell colSpan={6} className="text-center py-14 text-muted-foreground">
                  Loading members…
                </TableCell>
              </TableRow>
            ) : users.length === 0 ? (
              <TableRow>
                <TableCell colSpan={6} className="text-center py-14 text-muted-foreground">
                  No member profiles match your current filter.
                </TableCell>
              </TableRow>
            ) : (
              users.map((user, index) => {
                const age = computeAge(user.profile?.dateOfBirth);
                return (
                  <TableRow key={user._id || (user as any).id || `user_${index}`}>
                    <TableCell>
                      <div className="flex items-center gap-3">
                        <Avatar className="h-8.5 w-8.5">
                          <AvatarFallback className="font-display text-xs">
                            {user.profile?.fullName
                              ? user.profile.fullName[0].toUpperCase()
                              : user.email[0].toUpperCase()}
                          </AvatarFallback>
                        </Avatar>
                        <div className="min-w-0">
                          <div className="font-semibold text-foreground text-[13px] truncate">
                            {user.profile?.fullName || 'Incomplete Profile'}
                          </div>
                          <div className="text-[11px] text-muted-foreground truncate">
                            {user.email}
                          </div>
                        </div>
                      </div>
                    </TableCell>

                    <TableCell className="whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <Badge variant={user.profile?.gender === 'FEMALE' ? 'info' : 'secondary'}>
                          {user.profile?.gender === 'FEMALE'
                            ? 'Sister'
                            : user.profile?.gender === 'MALE'
                              ? 'Brother'
                              : 'Unset'}
                        </Badge>
                        {age && (
                          <span className="font-mono tabular-nums text-muted-foreground">
                            {age}y
                          </span>
                        )}
                      </div>
                    </TableCell>

                    <TableCell className="text-muted-foreground">
                      {formatLocation(user.profile as any)}
                    </TableCell>

                    <TableCell>
                      {user.profile?.isSelfieVerified ? (
                        <Badge variant="success">
                          <CheckCircle2 /> Verified
                        </Badge>
                      ) : (
                        <Badge variant="warning">Pending</Badge>
                      )}
                    </TableCell>

                    <TableCell>
                      {user.profile?.waliName ? (
                        <span className="text-primary font-semibold">
                          {user.profile.waliName}{' '}
                          <span className="text-muted-foreground font-normal">
                            ({user.profile.waliRelationship || 'Wali'})
                          </span>
                        </span>
                      ) : (
                        <span className="text-tertiary-foreground">Not assigned</span>
                      )}
                    </TableCell>

                    <TableCell className="text-right whitespace-nowrap">
                      <div className="inline-flex items-center justify-end gap-1.5">
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={() => setSelectedUser(user)}
                        >
                          <Eye className="w-3.5 h-3.5" />
                          <span>View</span>
                        </Button>
                        {user.role !== 'ADMIN' && (
                          <Button
                            size="sm"
                            variant="ghost"
                            aria-label={`Delete ${user.profile?.fullName || user.email}`}
                            onClick={() => setUserToDelete(user)}
                            className="text-muted-foreground hover:text-destructive hover:bg-destructive-soft px-2"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </Button>
                        )}
                      </div>
                    </TableCell>
                  </TableRow>
                );
              })
            )}
          </TableBody>
        </Table>
      </Card>

      {/* Member Dossier Dialog */}
      <Dialog open={!!selectedUser} onOpenChange={(open) => !open && setSelectedUser(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Member Profile Details</DialogTitle>
            <DialogDescription>Identity, religious practice, and Wali supervision record</DialogDescription>
          </DialogHeader>

          {selectedUser && (
            <div className="space-y-4 text-xs">
              <div className="flex items-center gap-3.5 pb-4 border-b border-border">
                <Avatar className="h-12 w-12">
                  <AvatarFallback className="font-display text-base">
                    {selectedUser.profile?.fullName?.[0] || selectedUser.email[0].toUpperCase()}
                  </AvatarFallback>
                </Avatar>
                <div className="min-w-0">
                  <h4 className="font-display text-lg font-semibold text-foreground truncate">
                    {selectedUser.profile?.fullName || 'Incomplete Profile'}
                  </h4>
                  <p className="text-xs text-muted-foreground">{selectedUser.email}</p>
                  <div className="flex flex-wrap items-center gap-1.5 mt-1.5">
                    <Badge variant="secondary">{selectedUser.role}</Badge>
                    {computeAge(selectedUser.profile?.dateOfBirth) && (
                      <Badge variant="outline" className="font-mono tabular-nums">
                        {computeAge(selectedUser.profile?.dateOfBirth)} yrs
                      </Badge>
                    )}
                    <Badge variant={selectedUser.profile?.isSelfieVerified ? 'success' : 'warning'}>
                      {selectedUser.profile?.isSelfieVerified ? 'Selfie Verified' : 'Unverified'}
                    </Badge>
                  </div>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="p-3 rounded-lg bg-muted border border-border">
                  <span className="text-[11px] text-muted-foreground uppercase tracking-[0.05em] block">
                    Sect & Practice
                  </span>
                  <span className="font-semibold text-foreground mt-1 block">
                    {selectedUser.profile?.sect || 'Sunni'} ·{' '}
                    {selectedUser.profile?.practicingLevel || 'Practicing'}
                  </span>
                </div>
                <div className="p-3 rounded-lg bg-muted border border-border">
                  <span className="text-[11px] text-muted-foreground uppercase tracking-[0.05em] block">
                    Profession & Location
                  </span>
                  <span className="font-semibold text-foreground mt-1 block">
                    {selectedUser.profile?.profession || 'Unspecified'} ·{' '}
                    {formatLocation(selectedUser.profile as any)}
                  </span>
                </div>
              </div>

              {selectedUser.profile?.waliName && (
                <div className="p-3.5 rounded-lg bg-primary-soft border border-primary-border space-y-1">
                  <span className="font-semibold text-primary block">
                    Wali (Guardian) Information
                  </span>
                  <p className="text-foreground">
                    {selectedUser.profile.waliName} ({selectedUser.profile.waliRelationship || 'Father'})
                  </p>
                  <p className="text-muted-foreground font-mono tabular-nums">
                    {selectedUser.profile.waliPhone || selectedUser.profile.waliEmail || 'N/A'}
                  </p>
                </div>
              )}
            </div>
          )}

          <DialogFooter>
            {selectedUser && (
              <>
                {selectedUser.profile?.isSelfieVerified ? (
                  <Button
                    size="sm"
                    variant="outline"
                    onClick={() => handleVerifySelfie(selectedUser._id, false)}
                  >
                    Revoke Verification
                  </Button>
                ) : (
                  <Button
                    size="sm"
                    variant="default"
                    onClick={() => handleVerifySelfie(selectedUser._id, true)}
                  >
                    Approve Verification
                  </Button>
                )}
                {selectedUser.role !== 'ADMIN' && (
                  <Button
                    size="sm"
                    variant="destructive"
                    onClick={() => setUserToDelete(selectedUser)}
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                    <span>Delete User</span>
                  </Button>
                )}
              </>
            )}
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Delete Confirmation Dialog */}
      <Dialog
        open={!!userToDelete}
        onOpenChange={(open) => !open && !isDeleting && setUserToDelete(null)}
      >
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Confirm User Deletion</DialogTitle>
            <DialogDescription>This permanent action cannot be undone.</DialogDescription>
          </DialogHeader>

          {userToDelete && (
            <div className="space-y-4 text-xs">
              <div className="flex items-start gap-3 p-3.5 rounded-lg bg-destructive-soft border border-destructive-border">
                <AlertTriangle className="w-4.5 h-4.5 text-destructive shrink-0 mt-0.5" />
                <p className="text-destructive leading-relaxed">
                  All profiles, photos, matches, and chat messages for this user will be permanently deleted.
                </p>
              </div>

              <div className="p-3.5 rounded-lg bg-muted border border-border space-y-1.5">
                <div className="flex justify-between gap-2">
                  <span className="text-muted-foreground">Target User</span>
                  <span className="font-semibold text-foreground">
                    {userToDelete.profile?.fullName || 'Anonymous Profile'}
                  </span>
                </div>
                <div className="flex justify-between gap-2">
                  <span className="text-muted-foreground">Email</span>
                  <span className="font-mono text-muted-foreground">{userToDelete.email}</span>
                </div>
              </div>
            </div>
          )}

          <DialogFooter>
            <Button
              variant="ghost"
              size="sm"
              disabled={isDeleting}
              onClick={() => setUserToDelete(null)}
            >
              Cancel
            </Button>
            <Button
              variant="destructive"
              size="sm"
              isLoading={isDeleting}
              onClick={confirmDeleteUser}
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>Yes, Permanently Delete</span>
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {notification && (
        <div
          role="status"
          className="animate-toast-in fixed bottom-6 right-6 z-50 shadcn-overlay px-4 py-3 flex items-center gap-2.5 text-xs max-w-sm"
        >
          {notification.type === 'success' ? (
            <CheckCircle className="w-4 h-4 text-primary shrink-0" />
          ) : (
            <AlertTriangle className="w-4 h-4 text-destructive shrink-0" />
          )}
          <span className="font-medium text-foreground">{notification.message}</span>
        </div>
      )}
    </div>
  );
}
