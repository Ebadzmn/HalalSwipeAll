'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/common/Card';
import { Badge } from '@/components/common/Badge';
import { Button } from '@/components/common/Button';
import { Modal } from '@/components/common/Modal';
import { userService } from '@/lib/services/user.service';
import { User, Profile, Gender, Role } from '@/lib/types';
import { Search, Filter, ShieldCheck, ShieldAlert, Eye, Ban, CheckCircle2, Trash2, AlertTriangle, CheckCircle } from 'lucide-react';

export default function UsersPage() {
  const [users, setUsers] = useState<(User & { profile?: Profile })[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [genderFilter, setGenderFilter] = useState<Gender | 'ALL'>('ALL');
  const [selectedUser, setSelectedUser] = useState<(User & { profile?: Profile }) | null>(null);
  const [userToDelete, setUserToDelete] = useState<(User & { profile?: Profile }) | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);
  const [notification, setNotification] = useState<{ type: 'success' | 'error'; message: string } | null>(null);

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
      if (selectedUser?._id === target._id) {
        setSelectedUser(null);
      }
      setUserToDelete(null);
      const name = target.profile?.fullName || target.email;
      setNotification({
        type: 'success',
        message: `User "${name}" and all associated data have been deleted successfully.`,
      });
      setTimeout(() => setNotification(null), 4000);
    } catch (err: any) {
      setNotification({
        type: 'error',
        message: err.response?.data?.message || err.message || 'Failed to delete user',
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
    } catch (err) {
      alert('Failed to update verification');
    }
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-white">
            User Directory
          </h1>
          <p className="text-sm text-slate-500 dark:text-slate-400">
            Manage profiles, roles, wali information, and verification status.
          </p>
        </div>
      </div>

      {/* Filter Bar */}
      <Card className="p-4">
        <div className="flex flex-col md:flex-row items-center gap-3">
          <div className="relative flex-1 w-full">
            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
            <input
              type="text"
              placeholder="Search by name, email, or phone number..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full pl-10 pr-4 py-2 text-sm bg-slate-50 dark:bg-slate-800/60 border border-slate-200 dark:border-slate-700 rounded-xl focus:outline-none focus:ring-2 focus:ring-emerald-500 text-slate-900 dark:text-slate-100 placeholder:text-slate-400"
            />
          </div>

          <div className="flex items-center gap-2 w-full md:w-auto">
            <Filter className="w-4 h-4 text-slate-400" />
            <select
              value={genderFilter}
              onChange={(e) => setGenderFilter(e.target.value as any)}
              className="px-3 py-2 text-sm bg-slate-50 dark:bg-slate-800/60 border border-slate-200 dark:border-slate-700 rounded-xl focus:outline-none focus:ring-2 focus:ring-emerald-500 text-slate-900 dark:text-slate-100"
            >
              <option value="ALL">All Genders</option>
              <option value="MALE">Brothers (Male)</option>
              <option value="FEMALE">Sisters (Female)</option>
            </select>
          </div>
        </div>
      </Card>

      {/* User Table */}
      <Card className="overflow-hidden p-0">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="bg-slate-50 dark:bg-slate-800/50 border-b border-slate-200 dark:border-slate-800 text-slate-500 dark:text-slate-400 text-xs uppercase font-semibold">
              <tr>
                <th className="px-6 py-3.5">User</th>
                <th className="px-6 py-3.5">Gender & Age</th>
                <th className="px-6 py-3.5">Location</th>
                <th className="px-6 py-3.5">Verification</th>
                <th className="px-6 py-3.5">Wali Supervision</th>
                <th className="px-6 py-3.5 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 dark:divide-slate-800 text-slate-700 dark:text-slate-200">
              {loading ? (
                <tr>
                  <td colSpan={6} className="text-center py-10 text-slate-400">
                    Loading users...
                  </td>
                </tr>
              ) : users.length === 0 ? (
                <tr>
                  <td colSpan={6} className="text-center py-10 text-slate-400">
                    No users found matching query.
                  </td>
                </tr>
              ) : (
                users.map((user, index) => (
                  <tr
                    key={user._id || (user as any).id || `user_${index}`}
                    className="hover:bg-slate-50/70 dark:hover:bg-slate-800/30 transition-colors"
                  >
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-full bg-emerald-100 dark:bg-emerald-950 flex items-center justify-center font-bold text-emerald-700 dark:text-emerald-400 text-sm">
                          {user.profile?.fullName ? user.profile.fullName[0] : user.email[0].toUpperCase()}
                        </div>
                        <div>
                          <div className="font-semibold text-slate-900 dark:text-white">
                            {user.profile?.fullName || 'Anonymous User'}
                          </div>
                          <div className="text-xs text-slate-400">{user.email}</div>
                        </div>
                      </div>
                    </td>
                    <td className="px-6 py-4">
                      <Badge variant={user.profile?.gender === 'FEMALE' ? 'info' : 'neutral'}>
                        {user.profile?.gender || 'N/A'}
                      </Badge>
                    </td>
                    <td className="px-6 py-4 text-xs">
                      {user.profile?.city ? `${user.profile.city}, ${user.profile.country}` : 'Not set'}
                    </td>
                    <td className="px-6 py-4">
                      {user.profile?.isSelfieVerified ? (
                        <Badge variant="success">
                          <CheckCircle2 className="w-3.5 h-3.5" /> Verified
                        </Badge>
                      ) : (
                        <Badge variant="warning">Pending</Badge>
                      )}
                    </td>
                    <td className="px-6 py-4 text-xs">
                      {user.profile?.waliName ? (
                        <span className="text-emerald-600 dark:text-emerald-400 font-medium">
                          {user.profile.waliName} ({user.profile.waliRelationship || 'Wali'})
                        </span>
                      ) : (
                        <span className="text-slate-400">Not Assigned</span>
                      )}
                    </td>
                    <td className="px-6 py-4 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={() => setSelectedUser(user)}
                          className="gap-1.5"
                        >
                          <Eye className="w-3.5 h-3.5" /> View
                        </Button>
                        {user.role !== 'ADMIN' && (
                          <Button
                            size="sm"
                            variant="danger"
                            onClick={() => setUserToDelete(user)}
                            className="gap-1.5 px-2.5 bg-rose-50 text-rose-600 hover:bg-rose-100 hover:text-rose-700 border border-rose-200 dark:bg-rose-950/40 dark:text-rose-400 dark:border-rose-900/50"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                            Delete
                          </Button>
                        )}
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </Card>

      {/* User Details Modal */}
      <Modal
        isOpen={!!selectedUser}
        onClose={() => setSelectedUser(null)}
        title="User Profile Details"
        maxWidth="lg"
      >
        {selectedUser && (
          <div className="space-y-5 text-sm">
            <div className="flex items-center gap-4 p-4 rounded-xl bg-slate-50 dark:bg-slate-800/50">
              <div className="w-14 h-14 rounded-full bg-emerald-600 flex items-center justify-center text-white font-bold text-xl">
                {selectedUser.profile?.fullName?.[0] || 'U'}
              </div>
              <div>
                <h4 className="text-lg font-bold text-slate-900 dark:text-white">
                  {selectedUser.profile?.fullName || 'No Name'}
                </h4>
                <p className="text-xs text-slate-500">{selectedUser.email}</p>
                <div className="flex items-center gap-2 mt-1">
                  <Badge variant="info">{selectedUser.role}</Badge>
                  <Badge variant={selectedUser.profile?.isSelfieVerified ? 'success' : 'warning'}>
                    {selectedUser.profile?.isSelfieVerified ? 'Selfie Verified' : 'Unverified'}
                  </Badge>
                </div>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 bg-slate-50 dark:bg-slate-800/30 rounded-lg">
                <span className="text-slate-400 block">Sect & Practice</span>
                <span className="font-semibold text-slate-800 dark:text-slate-200">
                  {selectedUser.profile?.sect || 'Sunni'} • {selectedUser.profile?.practicingLevel || 'Practicing'}
                </span>
              </div>
              <div className="p-3 bg-slate-50 dark:bg-slate-800/30 rounded-lg">
                <span className="text-slate-400 block">Profession</span>
                <span className="font-semibold text-slate-800 dark:text-slate-200">
                  {selectedUser.profile?.profession || 'Not Specified'}
                </span>
              </div>
            </div>

            {selectedUser.profile?.waliName && (
              <div className="p-3 bg-emerald-50/50 dark:bg-emerald-950/20 border border-emerald-200/60 dark:border-emerald-900/50 rounded-lg text-xs">
                <span className="font-bold text-emerald-800 dark:text-emerald-300 block mb-1">
                  Wali (Guardian) Information
                </span>
                <p>Name: {selectedUser.profile.waliName}</p>
                <p>Relationship: {selectedUser.profile.waliRelationship || 'Father'}</p>
                <p>Contact: {selectedUser.profile.waliPhone || selectedUser.profile.waliEmail || 'N/A'}</p>
              </div>
            )}

            <div className="flex items-center justify-end gap-3 pt-3 border-t border-slate-100 dark:border-slate-800">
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
                  variant="success"
                  onClick={() => handleVerifySelfie(selectedUser._id, true)}
                >
                  Approve Verification
                </Button>
              )}
              {selectedUser.role !== 'ADMIN' && (
                <Button
                  size="sm"
                  variant="danger"
                  className="gap-1.5"
                  onClick={() => setUserToDelete(selectedUser)}
                >
                  <Trash2 className="w-3.5 h-3.5" />
                  Delete User
                </Button>
              )}
            </div>
          </div>
        )}
      </Modal>

      {/* Modern Delete Confirmation Modal */}
      <Modal
        isOpen={!!userToDelete}
        onClose={() => !isDeleting && setUserToDelete(null)}
        title="Confirm User Deletion"
        maxWidth="md"
      >
        {userToDelete && (
          <div className="space-y-4">
            <div className="flex items-start gap-3.5 p-4 rounded-xl bg-rose-50/80 dark:bg-rose-950/30 border border-rose-200/80 dark:border-rose-900/60">
              <div className="w-10 h-10 rounded-full bg-rose-100 dark:bg-rose-900/50 flex items-center justify-center text-rose-600 dark:text-rose-400 shrink-0">
                <AlertTriangle className="w-5 h-5" />
              </div>
              <div className="space-y-1">
                <h4 className="font-semibold text-rose-900 dark:text-rose-300 text-sm">
                  Permanent Action Warning
                </h4>
                <p className="text-xs text-rose-700/90 dark:text-rose-300/80 leading-relaxed">
                  This action cannot be undone. It will permanently delete this user account along with all associated profiles, photos, matches, chat messages, and discovery feed records.
                </p>
              </div>
            </div>

            <div className="p-3.5 rounded-xl bg-slate-50 dark:bg-slate-800/50 border border-slate-100 dark:border-slate-800 space-y-1.5 text-xs">
              <div className="flex justify-between">
                <span className="text-slate-400">Target User:</span>
                <span className="font-semibold text-slate-800 dark:text-slate-200">
                  {userToDelete.profile?.fullName || 'Anonymous Profile'}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-400">Email:</span>
                <span className="text-slate-700 dark:text-slate-300 font-mono text-[11px]">
                  {userToDelete.email}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-400">Gender / Role:</span>
                <span className="text-slate-700 dark:text-slate-300">
                  {userToDelete.profile?.gender || 'N/A'} • {userToDelete.role}
                </span>
              </div>
            </div>

            <div className="flex items-center justify-end gap-2.5 pt-3 border-t border-slate-100 dark:border-slate-800">
              <Button
                variant="outline"
                size="sm"
                disabled={isDeleting}
                onClick={() => setUserToDelete(null)}
              >
                Cancel
              </Button>
              <Button
                variant="danger"
                size="sm"
                isLoading={isDeleting}
                onClick={confirmDeleteUser}
                className="gap-1.5"
              >
                <Trash2 className="w-3.5 h-3.5" />
                Yes, Permanently Delete
              </Button>
            </div>
          </div>
        )}
      </Modal>

      {/* Floating Modern Notification / Toast */}
      {notification && (
        <div className="fixed bottom-6 right-6 z-50 animate-in fade-in slide-in-from-bottom-5 duration-200">
          <div
            className={`flex items-center gap-3 px-4 py-3 rounded-2xl shadow-xl border text-sm max-w-md ${
              notification.type === 'success'
                ? 'bg-emerald-900/90 text-white border-emerald-700/60 backdrop-blur-md'
                : 'bg-rose-900/90 text-white border-rose-700/60 backdrop-blur-md'
            }`}
          >
            {notification.type === 'success' ? (
              <CheckCircle className="w-5 h-5 text-emerald-300 shrink-0" />
            ) : (
              <AlertTriangle className="w-5 h-5 text-rose-300 shrink-0" />
            )}
            <p className="text-xs font-medium leading-relaxed">{notification.message}</p>
          </div>
        </div>
      )}
    </div>
  );
}
