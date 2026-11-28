'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/common/Card';
import { Button } from '@/components/common/Button';
import { Badge } from '@/components/common/Badge';
import { Modal } from '@/components/common/Modal';
import { userService } from '@/lib/services/user.service';
import {
  AlertTriangle,
  CheckCircle,
  Trash2,
  UserX,
  FileText,
  Clock,
  User,
  ExternalLink,
  MessageSquare,
  ShieldAlert,
} from 'lucide-react';

export default function ReportsPage() {
  const [reports, setReports] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<'PENDING' | 'RESOLVED' | 'DISMISSED' | 'ALL'>('PENDING');

  // Modal Confirmations
  const [targetToDelete, setTargetToDelete] = useState<{
    type: 'POST' | 'COMMENT' | 'USER';
    id: string;
    name: string;
    reportId?: string;
  } | null>(null);
  const [isProcessing, setIsProcessing] = useState(false);
  const [notification, setNotification] = useState<{ type: 'success' | 'error'; message: string } | null>(null);

  const fetchReports = async () => {
    setLoading(true);
    try {
      const data = await userService.getReports(statusFilter !== 'ALL' ? statusFilter : undefined);
      setReports(data);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchReports();
  }, [statusFilter]);

  const handleResolve = async (id: string, status: string) => {
    try {
      await userService.resolveReport(id, status);
      setReports((prev) =>
        statusFilter === 'ALL'
          ? prev.map((r) => (r._id === id ? { ...r, status } : r))
          : prev.filter((r) => r._id !== id)
      );
      setNotification({
        type: 'success',
        message: `Report marked as ${status.toLowerCase()}.`,
      });
      setTimeout(() => setNotification(null), 3500);
    } catch (err: any) {
      setNotification({
        type: 'error',
        message: err.message || 'Failed to update report status',
      });
      setTimeout(() => setNotification(null), 4000);
    }
  };

  const handleConfirmDelete = async () => {
    if (!targetToDelete) return;
    setIsProcessing(true);
    try {
      if (targetToDelete.type === 'POST') {
        await userService.deletePost(targetToDelete.id);
        if (targetToDelete.reportId) {
          setReports((prev) =>
            statusFilter === 'ALL'
              ? prev.map((r) => (r._id === targetToDelete.reportId ? { ...r, status: 'RESOLVED', targetPostId: null } : r))
              : prev.filter((r) => r._id !== targetToDelete.reportId)
          );
        }
        setNotification({
          type: 'success',
          message: 'Discussion post has been permanently removed.',
        });
      } else if (targetToDelete.type === 'COMMENT') {
        await userService.deleteComment(targetToDelete.id);
        if (targetToDelete.reportId) {
          setReports((prev) =>
            statusFilter === 'ALL'
              ? prev.map((r) => (r._id === targetToDelete.reportId ? { ...r, status: 'RESOLVED', targetCommentId: null } : r))
              : prev.filter((r) => r._id !== targetToDelete.reportId)
          );
        }
        setNotification({
          type: 'success',
          message: 'Comment has been permanently removed.',
        });
      } else {
        await userService.deleteUser(targetToDelete.id);
        setReports((prev) => prev.filter((r) => r.reportedId?._id !== targetToDelete.id));
        setNotification({
          type: 'success',
          message: `User account "${targetToDelete.name}" and all data permanently deleted.`,
        });
      }
      setTargetToDelete(null);
      setTimeout(() => setNotification(null), 4000);
    } catch (err: any) {
      setNotification({
        type: 'error',
        message: err.response?.data?.message || err.message || 'Operation failed',
      });
      setTimeout(() => setNotification(null), 4000);
    } finally {
      setIsProcessing(false);
    }
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-white flex items-center gap-2.5">
            <ShieldAlert className="w-6 h-6 text-rose-500" />
            Safety & Moderation Reports
          </h1>
          <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
            Review community flags for discussion posts, offensive comments, or abusive profiles.
          </p>
        </div>

        {/* Filter */}
        <div className="flex items-center gap-2">
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value as any)}
            className="px-3.5 py-2 text-sm bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl focus:outline-none focus:ring-2 focus:ring-emerald-500 text-slate-900 dark:text-slate-100 font-medium"
          >
            <option value="PENDING">Pending Reports</option>
            <option value="RESOLVED">Resolved Reports</option>
            <option value="DISMISSED">Dismissed Reports</option>
            <option value="ALL">All Reports</option>
          </select>
        </div>
      </div>

      {/* Reports List */}
      {loading ? (
        <Card className="text-center py-16 text-slate-400">
          Loading moderation reports...
        </Card>
      ) : reports.length === 0 ? (
        <Card className="text-center py-16">
          <CheckCircle className="w-12 h-12 text-emerald-500 mx-auto opacity-60" />
          <h3 className="text-lg font-semibold text-slate-800 dark:text-slate-200 mt-3">
            Zero Pending Reports
          </h3>
          <p className="text-sm text-slate-400 mt-1">
            Community moderation is clean and in full compliance.
          </p>
        </Card>
      ) : (
        <div className="space-y-4">
          {reports.map((report) => {
            const snapshot = report.targetSnapshot;
            const livePost = report.targetPostId;
            const liveComment = report.targetCommentId;
            const hasPost = Boolean(livePost || snapshot?.postTitle || snapshot?.postContent);
            const hasComment = Boolean(liveComment || snapshot?.commentContent);

            const reportedUser = report.reportedId || liveComment?.userId || livePost?.userId;
            const reportedDisplay = reportedUser?.fullName
              ? `${reportedUser.fullName} (${reportedUser.email})`
              : reportedUser?.email ||
                (snapshot?.reportedName && snapshot?.reportedEmail
                  ? `${snapshot.reportedName} (${snapshot.reportedEmail})`
                  : snapshot?.reportedEmail || snapshot?.reportedName || 'Account Removed');

            const reporterDisplay = report.reporterId?.fullName
              ? `${report.reporterId.fullName} (${report.reporterId.email})`
              : report.reporterId?.email || 'Anonymous / Unknown';

            const targetBadgeLabel =
              report.targetType === 'COMMENT' || hasComment
                ? 'Comment Report'
                : report.targetType === 'POST' || hasPost
                  ? 'Post Report'
                  : 'User Flag';

            return (
              <Card
                key={report._id}
                className="space-y-4 border-l-4 border-l-rose-500 bg-white dark:bg-slate-900"
              >
                {/* Header status bar */}
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <Badge variant={report.targetType === 'POST' || report.targetType === 'COMMENT' ? 'info' : 'danger'}>
                      {targetBadgeLabel}
                    </Badge>
                    <span className="text-xs text-slate-400 flex items-center gap-1">
                      <Clock className="w-3.5 h-3.5" />
                      {new Date(report.createdAt).toLocaleString()}
                    </span>
                  </div>
                  <Badge variant={report.status === 'PENDING' ? 'warning' : 'success'}>
                    {report.status}
                  </Badge>
                </div>

                {/* Parties Involved */}
                <div className="grid grid-cols-1 md:grid-cols-2 gap-3 text-xs bg-slate-50 dark:bg-slate-800/40 p-3.5 rounded-xl border border-slate-100 dark:border-slate-800">
                  <div>
                    <span className="text-slate-400 block font-medium">Reported By:</span>
                    <span className="font-semibold text-slate-800 dark:text-slate-200 flex items-center gap-1.5 mt-0.5">
                      <User className="w-3.5 h-3.5 text-slate-400" />
                      {reporterDisplay}
                    </span>
                  </div>
                  <div>
                    <span className="text-slate-400 block font-medium">Reported User / Author:</span>
                    <span className="font-semibold text-rose-600 dark:text-rose-400 flex items-center gap-1.5 mt-0.5">
                      <User className="w-3.5 h-3.5 text-rose-400" />
                      {reportedDisplay}
                    </span>
                  </div>
                </div>

                {/* Report Reason & Description */}
                <div className="space-y-1.5">
                  <div className="flex items-center gap-2">
                    <span className="text-xs font-bold uppercase tracking-wider text-slate-400">Reason:</span>
                    <span className="text-sm font-semibold text-slate-900 dark:text-white">
                      {report.reason}
                    </span>
                  </div>
                  {report.description && (
                    <p className="text-xs text-slate-600 dark:text-slate-300 bg-slate-50 dark:bg-slate-800/30 p-3 rounded-lg border border-slate-100 dark:border-slate-800 italic">
                      "{report.description}"
                    </p>
                  )}
                </div>

                {/* Target Comment Preview Card */}
                {hasComment && (
                  <div className="p-3.5 rounded-xl bg-rose-50/60 dark:bg-rose-950/20 border border-rose-200/80 dark:border-rose-900/40 space-y-2">
                    <div className="flex items-center justify-between text-xs font-semibold text-rose-900 dark:text-rose-300">
                      <span className="flex items-center gap-1.5">
                        <MessageSquare className="w-4 h-4 text-rose-600 dark:text-rose-400" />
                        Reported Comment Content:
                      </span>
                      <div className="flex items-center gap-1.5">
                        {(liveComment?.isAnonymous || snapshot?.isAnonymous) && (
                          <span className="text-[11px] px-2 py-0.5 rounded-md bg-rose-200/60 dark:bg-rose-900/50 text-rose-800 dark:text-rose-200">
                            Posted Anonymously
                          </span>
                        )}
                        {!liveComment && (
                          <span className="text-[11px] px-2 py-0.5 rounded-md bg-slate-200 dark:bg-slate-800 text-slate-600 dark:text-slate-300">
                            Removed • Snapshot
                          </span>
                        )}
                      </div>
                    </div>
                    <p className="text-xs text-slate-800 dark:text-slate-200 leading-relaxed">
                      {liveComment?.content || snapshot?.commentContent}
                    </p>
                  </div>
                )}

                {/* Target Post Preview Card (If reported content is a Post or Comment parent) */}
                {hasPost && (
                  <div className="p-3.5 rounded-xl bg-amber-50/60 dark:bg-amber-950/20 border border-amber-200/80 dark:border-amber-900/40 space-y-2">
                    <div className="flex items-center justify-between text-xs font-semibold text-amber-900 dark:text-amber-300">
                      <span className="flex items-center gap-1.5">
                        <FileText className="w-4 h-4 text-amber-600 dark:text-amber-400" />
                        {hasComment ? 'Parent Discussion Post:' : 'Reported Discussion Post Content:'}
                      </span>
                      <div className="flex items-center gap-1.5">
                        <span className="text-[11px] px-2 py-0.5 rounded-md bg-amber-200/50 dark:bg-amber-900/40 text-amber-800 dark:text-amber-300">
                          {livePost?.category || snapshot?.postCategory || 'General'}
                        </span>
                        {!livePost && (
                          <span className="text-[11px] px-2 py-0.5 rounded-md bg-slate-200 dark:bg-slate-800 text-slate-600 dark:text-slate-300">
                            Removed • Snapshot
                          </span>
                        )}
                      </div>
                    </div>

                    <h5 className="text-sm font-bold text-slate-900 dark:text-white">
                      {livePost?.title || snapshot?.postTitle}
                    </h5>
                    <p className="text-xs text-slate-700 dark:text-slate-300 line-clamp-3 leading-relaxed">
                      {livePost?.content || snapshot?.postContent}
                    </p>

                    {livePost && (
                      <div className="flex items-center gap-4 text-[11px] text-slate-500 pt-1">
                        <span>Likes: {livePost.likesCount || 0}</span>
                        <span>Comments: {livePost.commentsCount || 0}</span>
                        {livePost.isAnonymous && (
                          <span className="text-rose-500 font-semibold">(Posted Anonymously)</span>
                        )}
                      </div>
                    )}
                  </div>
                )}

                {/* Actions Bar */}
                <div className="flex flex-wrap items-center justify-between gap-2.5 pt-3 border-t border-slate-100 dark:border-slate-800">
                  <div className="flex items-center gap-2">
                    {report.status === 'PENDING' && (
                      <>
                        <Button
                          size="sm"
                          variant="ghost"
                          onClick={() => handleResolve(report._id, 'DISMISSED')}
                        >
                          Dismiss Flag
                        </Button>
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={() => handleResolve(report._id, 'RESOLVED')}
                          className="gap-1.5"
                        >
                          <CheckCircle className="w-3.5 h-3.5 text-emerald-600" /> Mark Resolved
                        </Button>
                      </>
                    )}
                  </div>

                  <div className="flex items-center gap-2">
                    {/* Delete Comment Action */}
                    {liveComment?._id && (
                      <Button
                        size="sm"
                        variant="danger"
                        onClick={() =>
                          setTargetToDelete({
                            type: 'COMMENT',
                            id: liveComment._id,
                            name: liveComment.content?.slice(0, 60) || 'Comment',
                            reportId: report._id,
                          })
                        }
                        className="gap-1.5 bg-amber-600 hover:bg-amber-700 text-white"
                      >
                        <Trash2 className="w-3.5 h-3.5" /> Delete Comment
                      </Button>
                    )}

                    {/* Delete Post Action */}
                    {livePost?._id && (
                      <Button
                        size="sm"
                        variant="danger"
                        onClick={() =>
                          setTargetToDelete({
                            type: 'POST',
                            id: livePost._id,
                            name: livePost.title,
                            reportId: report._id,
                          })
                        }
                        className="gap-1.5 bg-amber-600 hover:bg-amber-700 text-white"
                      >
                        <Trash2 className="w-3.5 h-3.5" /> Delete Post
                      </Button>
                    )}

                    {/* Delete / Ban User Action */}
                    {reportedUser?._id && reportedUser.role !== 'ADMIN' && (
                      <Button
                        size="sm"
                        variant="danger"
                        onClick={() =>
                          setTargetToDelete({
                            type: 'USER',
                            id: reportedUser._id,
                            name: reportedUser.email,
                            reportId: report._id,
                          })
                        }
                        className="gap-1.5"
                      >
                        <UserX className="w-3.5 h-3.5" /> Delete Offender User
                      </Button>
                    )}
                  </div>
                </div>
              </Card>
            );
          })}
        </div>
      )}

      {/* Confirmation Modal for Delete Post / Delete Comment / Delete User */}
      <Modal
        isOpen={!!targetToDelete}
        onClose={() => !isProcessing && setTargetToDelete(null)}
        title={
          targetToDelete?.type === 'POST'
            ? 'Delete Reported Discussion Post'
            : targetToDelete?.type === 'COMMENT'
              ? 'Delete Reported Comment'
              : 'Delete Offending User'
        }
        maxWidth="md"
      >
        {targetToDelete && (
          <div className="space-y-4 text-sm">
            <div className="flex items-start gap-3.5 p-4 rounded-xl bg-rose-50/80 dark:bg-rose-950/30 border border-rose-200/80 dark:border-rose-900/60">
              <div className="w-10 h-10 rounded-full bg-rose-100 dark:bg-rose-900/50 flex items-center justify-center text-rose-600 dark:text-rose-400 shrink-0">
                <AlertTriangle className="w-5 h-5" />
              </div>
              <div className="space-y-1">
                <h4 className="font-semibold text-rose-900 dark:text-rose-300 text-sm">
                  Confirm Administrative Removal
                </h4>
                <p className="text-xs text-rose-700/90 dark:text-rose-300/80 leading-relaxed">
                  {targetToDelete.type === 'POST'
                    ? 'This will immediately and permanently erase this discussion post and all user replies attached to it.'
                    : targetToDelete.type === 'COMMENT'
                      ? 'This will immediately and permanently remove this comment from the discussion.'
                      : `This will permanently delete the user account (${targetToDelete.name}), deleting all their profiles, matches, messages, and posts.`}
                </p>
              </div>
            </div>

            <div className="p-3 rounded-xl bg-slate-50 dark:bg-slate-800/40 border border-slate-100 dark:border-slate-800 text-xs">
              <span className="text-slate-400 block font-medium">Target:</span>
              <span className="font-semibold text-slate-800 dark:text-slate-200 text-sm">
                {targetToDelete.name}
              </span>
            </div>

            <div className="flex items-center justify-end gap-2.5 pt-3 border-t border-slate-100 dark:border-slate-800">
              <Button
                variant="outline"
                size="sm"
                disabled={isProcessing}
                onClick={() => setTargetToDelete(null)}
              >
                Cancel
              </Button>
              <Button
                variant="danger"
                size="sm"
                isLoading={isProcessing}
                onClick={handleConfirmDelete}
                className="gap-1.5"
              >
                <Trash2 className="w-3.5 h-3.5" />
                {targetToDelete.type === 'POST'
                  ? 'Yes, Delete Post'
                  : targetToDelete.type === 'COMMENT'
                    ? 'Yes, Delete Comment'
                    : 'Yes, Delete User'}
              </Button>
            </div>
          </div>
        )}
      </Modal>

      {/* Floating Modern Toast Notification */}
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
