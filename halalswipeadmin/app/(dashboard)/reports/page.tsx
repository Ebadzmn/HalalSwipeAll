'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Tabs, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { userService } from '@/lib/services/user.service';
import {
  AlertTriangle,
  CheckCircle,
  Trash2,
  UserX,
  FileText,
  Clock,
  User,
  MessageSquare,
  ShieldCheck,
} from 'lucide-react';

export default function ReportsPage() {
  const [reports, setReports] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<'PENDING' | 'RESOLVED' | 'DISMISSED' | 'ALL'>(
    'PENDING'
  );

  const [targetToDelete, setTargetToDelete] = useState<{
    type: 'POST' | 'COMMENT' | 'USER';
    id: string;
    name: string;
    reportId?: string;
  } | null>(null);
  const [isProcessing, setIsProcessing] = useState(false);
  const [notification, setNotification] = useState<{
    type: 'success' | 'error';
    message: string;
  } | null>(null);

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
              ? prev.map((r) =>
                  r._id === targetToDelete.reportId
                    ? { ...r, status: 'RESOLVED', targetPostId: null }
                    : r
                )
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
              ? prev.map((r) =>
                  r._id === targetToDelete.reportId
                    ? { ...r, status: 'RESOLVED', targetCommentId: null }
                    : r
                )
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
          message: `Account "${targetToDelete.name}" and associated records permanently removed.`,
        });
      }
      setTargetToDelete(null);
      setTimeout(() => setNotification(null), 4000);
    } catch (err: any) {
      setNotification({
        type: 'error',
        message: err.response?.data?.message || err.message || 'Moderation action failed',
      });
      setTimeout(() => setNotification(null), 4000);
    } finally {
      setIsProcessing(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
        <div>
          <div className="text-[11px] font-semibold uppercase tracking-[0.08em] text-primary">
            Trust & Safety Moderation
          </div>
          <h1 className="font-display text-[26px] leading-[1.2] font-semibold tracking-[-0.02em] text-foreground mt-1">
            Safety Reports
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Review flagged members, forum posts, and comments with preserved evidence snapshots.
          </p>
        </div>

        <Tabs value={statusFilter} onValueChange={(v) => setStatusFilter(v as any)}>
          <TabsList>
            <TabsTrigger value="PENDING">
              <span>Pending</span>
              {statusFilter === 'PENDING' && reports.length > 0 && (
                <span className="font-mono tabular-nums text-[10px] px-1.5 rounded-full bg-white/25">
                  {reports.length}
                </span>
              )}
            </TabsTrigger>
            <TabsTrigger value="RESOLVED">Resolved</TabsTrigger>
            <TabsTrigger value="DISMISSED">Dismissed</TabsTrigger>
            <TabsTrigger value="ALL">All</TabsTrigger>
          </TabsList>
        </Tabs>
      </div>

      {loading ? (
        <Card className="py-16 text-center items-center text-xs text-muted-foreground">
          Loading safety reports…
        </Card>
      ) : reports.length === 0 ? (
        <Card className="py-16 text-center items-center gap-2">
          <div className="w-11 h-11 rounded-full bg-primary-soft border border-primary-border text-primary flex items-center justify-center">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <h3 className="font-display text-lg font-semibold text-foreground pt-1">
            Zero Pending Reports
          </h3>
          <p className="text-xs text-muted-foreground">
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
              <Card key={report._id} className="p-5 sm:p-6 gap-4">
                <div className="flex flex-wrap items-center justify-between gap-2 pb-3.5 border-b border-border">
                  <div className="flex items-center gap-2.5">
                    <Badge
                      variant={
                        report.targetType === 'POST' || report.targetType === 'COMMENT'
                          ? 'info'
                          : 'destructive'
                      }
                    >
                      {targetBadgeLabel}
                    </Badge>
                    <span className="text-xs text-muted-foreground font-mono tabular-nums inline-flex items-center gap-1">
                      <Clock className="w-3.5 h-3.5" />
                      {new Date(report.createdAt).toLocaleString()}
                    </span>
                  </div>
                  <Badge variant={report.status === 'PENDING' ? 'warning' : 'success'}>
                    {report.status}
                  </Badge>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-3 text-xs bg-muted/65 p-3.5 rounded-lg border border-border">
                  <div>
                    <span className="text-[11px] uppercase tracking-[0.05em] text-muted-foreground block font-semibold">
                      Reported By
                    </span>
                    <span className="font-semibold text-foreground flex items-center gap-1.5 mt-1">
                      <User className="w-3.5 h-3.5 text-primary shrink-0" />
                      <span className="truncate">{reporterDisplay}</span>
                    </span>
                  </div>
                  <div>
                    <span className="text-[11px] uppercase tracking-[0.05em] text-muted-foreground block font-semibold">
                      Reported User / Author
                    </span>
                    <span className="font-semibold text-destructive flex items-center gap-1.5 mt-1">
                      <User className="w-3.5 h-3.5 text-destructive shrink-0" />
                      <span className="truncate">{reportedDisplay}</span>
                    </span>
                  </div>
                </div>

                <div className="space-y-1.5">
                  <div className="flex items-center gap-2">
                    <span className="text-[11px] font-semibold uppercase tracking-[0.06em] text-muted-foreground">
                      Reason:
                    </span>
                    <span className="text-sm font-semibold text-foreground">{report.reason}</span>
                  </div>
                  {report.description && (
                    <p className="text-xs text-muted-foreground bg-muted/45 p-3 rounded-lg border border-border italic">
                      “{report.description}”
                    </p>
                  )}
                </div>

                {hasComment && (
                  <div className="p-3.5 rounded-lg bg-destructive-soft/75 border border-destructive-border space-y-2">
                    <div className="flex flex-wrap items-center justify-between gap-2 text-xs font-semibold text-destructive">
                      <span className="inline-flex items-center gap-1.5">
                        <MessageSquare className="w-3.5 h-3.5" />
                        Reported Comment Content
                      </span>
                      <div className="flex items-center gap-1.5">
                        {(liveComment?.isAnonymous || snapshot?.isAnonymous) && (
                          <Badge variant="destructive">Posted Anonymously</Badge>
                        )}
                        {!liveComment && <Badge variant="secondary">Removed · Snapshot</Badge>}
                      </div>
                    </div>
                    <p className="text-xs text-foreground leading-relaxed">
                      {liveComment?.content || snapshot?.commentContent}
                    </p>
                  </div>
                )}

                {hasPost && (
                  <div className="p-3.5 rounded-lg bg-warning-soft/75 border border-warning-border space-y-2">
                    <div className="flex flex-wrap items-center justify-between gap-2 text-xs font-semibold text-warning">
                      <span className="inline-flex items-center gap-1.5">
                        <FileText className="w-3.5 h-3.5" />
                        {hasComment ? 'Parent Discussion Post' : 'Reported Discussion Post'}
                      </span>
                      <div className="flex items-center gap-1.5">
                        <Badge variant="warning">
                          {livePost?.category || snapshot?.postCategory || 'General'}
                        </Badge>
                        {!livePost && <Badge variant="secondary">Removed · Snapshot</Badge>}
                      </div>
                    </div>

                    <h4 className="text-sm font-semibold text-foreground">
                      {livePost?.title || snapshot?.postTitle}
                    </h4>
                    <p className="text-xs text-muted-foreground line-clamp-3 leading-relaxed">
                      {livePost?.content || snapshot?.postContent}
                    </p>

                    {livePost && (
                      <div className="flex items-center gap-4 text-[11px] text-muted-foreground font-mono tabular-nums pt-1">
                        <span>{livePost.likesCount || 0} likes</span>
                        <span>{livePost.commentsCount || 0} replies</span>
                        {livePost.isAnonymous && (
                          <span className="font-sans text-destructive font-semibold">
                            · Posted Anonymously
                          </span>
                        )}
                      </div>
                    )}
                  </div>
                )}

                <div className="flex flex-wrap items-center justify-between gap-2.5 pt-3 border-t border-border">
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
                          variant="default"
                          onClick={() => handleResolve(report._id, 'RESOLVED')}
                        >
                          <CheckCircle className="w-3.5 h-3.5" />
                          <span>Mark Resolved</span>
                        </Button>
                      </>
                    )}
                  </div>

                  <div className="flex flex-wrap items-center gap-2">
                    {liveComment?._id && (
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() =>
                          setTargetToDelete({
                            type: 'COMMENT',
                            id: liveComment._id,
                            name: liveComment.content?.slice(0, 60) || 'Comment',
                            reportId: report._id,
                          })
                        }
                        className="text-destructive border-destructive-border hover:bg-destructive-soft hover:text-destructive"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                        <span>Delete Comment</span>
                      </Button>
                    )}

                    {livePost?._id && (
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() =>
                          setTargetToDelete({
                            type: 'POST',
                            id: livePost._id,
                            name: livePost.title,
                            reportId: report._id,
                          })
                        }
                        className="text-destructive border-destructive-border hover:bg-destructive-soft hover:text-destructive"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                        <span>Delete Post</span>
                      </Button>
                    )}

                    {reportedUser?._id && reportedUser.role !== 'ADMIN' && (
                      <Button
                        size="sm"
                        variant="destructive"
                        onClick={() =>
                          setTargetToDelete({
                            type: 'USER',
                            id: reportedUser._id,
                            name: reportedUser.email,
                            reportId: report._id,
                          })
                        }
                      >
                        <UserX className="w-3.5 h-3.5" />
                        <span>Delete Offender</span>
                      </Button>
                    )}
                  </div>
                </div>
              </Card>
            );
          })}
        </div>
      )}

      <Dialog
        open={!!targetToDelete}
        onOpenChange={(open) => !open && !isProcessing && setTargetToDelete(null)}
      >
        <DialogContent>
          <DialogHeader>
            <DialogTitle>
              {targetToDelete?.type === 'POST'
                ? 'Delete Reported Discussion Post'
                : targetToDelete?.type === 'COMMENT'
                  ? 'Delete Reported Comment'
                  : 'Delete Offending User'}
            </DialogTitle>
            <DialogDescription>
              Confirm permanent administrative removal.
            </DialogDescription>
          </DialogHeader>

          {targetToDelete && (
            <div className="space-y-4 text-xs">
              <div className="flex items-start gap-3 p-3.5 rounded-lg bg-destructive-soft border border-destructive-border">
                <AlertTriangle className="w-4.5 h-4.5 text-destructive shrink-0 mt-0.5" />
                <p className="text-destructive leading-relaxed">
                  {targetToDelete.type === 'POST'
                    ? 'This permanently removes the discussion post and its attached replies. The case snapshot remains archived.'
                    : targetToDelete.type === 'COMMENT'
                      ? 'This permanently removes the reported comment from the discussion thread.'
                      : `This permanently deletes "${targetToDelete.name}" along with all profile records, matches, and messages.`}
                </p>
              </div>

              <div className="p-3 rounded-lg bg-muted border border-border">
                <span className="text-muted-foreground block">Target</span>
                <span className="font-semibold text-foreground mt-0.5 block">
                  {targetToDelete.name}
                </span>
              </div>
            </div>
          )}

          <DialogFooter>
            <Button
              variant="ghost"
              size="sm"
              disabled={isProcessing}
              onClick={() => setTargetToDelete(null)}
            >
              Cancel
            </Button>
            <Button
              variant="destructive"
              size="sm"
              isLoading={isProcessing}
              onClick={handleConfirmDelete}
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>
                {targetToDelete?.type === 'POST'
                  ? 'Yes, Delete Post'
                  : targetToDelete?.type === 'COMMENT'
                    ? 'Yes, Delete Comment'
                    : 'Yes, Delete User'}
              </span>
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
