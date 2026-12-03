'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Label } from '@/components/ui/label';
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
import { Tabs, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { userService } from '@/lib/services/user.service';
import {
  ShieldCheck,
  X,
  Check,
  Eye,
  AlertCircle,
  FileText,
  UserCheck,
  RefreshCw,
  Search,
  CheckCircle2,
} from 'lucide-react';
import { getImageUrl } from '@/lib/constants/config';

const REJECTION_OPTIONS = [
  {
    value: 'ID document photo is blurry or unreadable',
    label: 'ID document photo is blurry or unreadable',
  },
  {
    value: 'Face in live selfie does not match ID document photo',
    label: 'Live selfie does not match ID portrait',
  },
  {
    value: 'Invalid, junk, or expired identification document',
    label: 'Invalid, junk, or expired identification document',
  },
  {
    value: 'Back side of ID document was missing or unreadable',
    label: 'Back side of ID document missing or unreadable',
  },
  {
    value: 'Other',
    label: 'Other (write custom admin note)',
  },
];

function formatDocTypeLabel(docType?: string): string {
  switch (docType) {
    case 'PASSPORT':
      return 'Passport';
    case 'STATE_ID':
      return 'State ID';
    default:
      return "US Driver's License";
  }
}

export default function VerificationsPage() {
  const [items, setItems] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<
    'PENDING_REVIEW' | 'APPROVED' | 'REJECTED' | 'ALL'
  >('PENDING_REVIEW');
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedImage, setSelectedImage] = useState<string | null>(null);
  const [rejectingItem, setRejectingItem] = useState<any | null>(null);
  const [rejectionReason, setRejectionReason] = useState('ID document photo is blurry or unreadable');
  const [customNote, setCustomNote] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const loadData = async (filter = statusFilter) => {
    setLoading(true);
    try {
      const data = await userService.getPendingVerifications(filter);
      setItems(Array.isArray(data) ? data : []);
    } catch (err) {
      console.error('Failed to load verifications', err);
      setItems([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadData(statusFilter);
  }, [statusFilter]);

  const handleApprove = async (item: any) => {
    setSubmitting(true);
    const targetId = item.userId || item._id;
    try {
      await userService.reviewVerification(targetId, 'APPROVED');
      if (statusFilter === 'PENDING_REVIEW') {
        setItems((prev) => prev.filter((i) => (i.userId || i._id) !== targetId));
      } else {
        setItems((prev) =>
          prev.map((i) =>
            (i.userId || i._id) === targetId
              ? { ...i, verificationStatus: 'APPROVED', isVerified: true, rejectionReason: null }
              : i
          )
        );
      }
    } catch (err) {
      console.error('Failed to approve verification', err);
    } finally {
      setSubmitting(false);
    }
  };

  const handleConfirmReject = async () => {
    if (!rejectingItem) return;
    setSubmitting(true);
    const targetId = rejectingItem.userId || rejectingItem._id;
    const finalReason =
      rejectionReason === 'Other'
        ? customNote.trim() || 'Verification documents could not be validated.'
        : rejectionReason;
    try {
      await userService.reviewVerification(targetId, 'REJECTED', finalReason);
      if (statusFilter === 'PENDING_REVIEW') {
        setItems((prev) => prev.filter((i) => (i.userId || i._id) !== targetId));
      } else {
        setItems((prev) =>
          prev.map((i) =>
            (i.userId || i._id) === targetId
              ? {
                  ...i,
                  verificationStatus: 'REJECTED',
                  isVerified: false,
                  rejectionReason: finalReason,
                }
              : i
          )
        );
      }
    } catch (err) {
      console.error('Failed to reject verification', err);
    } finally {
      setSubmitting(false);
      setRejectingItem(null);
      setCustomNote('');
    }
  };

  const filteredItems = items.filter((item) => {
    if (!searchQuery.trim()) return true;
    const q = searchQuery.toLowerCase();
    return (
      (item.fullName && item.fullName.toLowerCase().includes(q)) ||
      (item.email && item.email.toLowerCase().includes(q)) ||
      (item.nidNumber && item.nidNumber.toLowerCase().includes(q)) ||
      (item.phoneNumber && item.phoneNumber.toLowerCase().includes(q))
    );
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
        <div>
          <div className="text-[11px] font-semibold uppercase tracking-[0.08em] text-primary">
            Identity Verification Queue
          </div>
          <h1 className="font-display text-[26px] leading-[1.2] font-semibold tracking-[-0.02em] text-foreground mt-1">
            Document & Live Selfie Review
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Inspect submitted ID documents alongside live gesture selfies before granting discovery access.
          </p>
        </div>

        <Button size="sm" variant="outline" onClick={() => loadData(statusFilter)}>
          <RefreshCw className="w-3.5 h-3.5" />
          <span>Refresh Queue</span>
        </Button>
      </div>

      {/* shadcn/ui Tabs + Search Input */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
        <Tabs value={statusFilter} onValueChange={(v) => setStatusFilter(v as any)}>
          <TabsList>
            <TabsTrigger value="PENDING_REVIEW">
              <span>Pending Review</span>
              {statusFilter === 'PENDING_REVIEW' && items.length > 0 && (
                <span className="font-mono tabular-nums text-[10px] px-1.5 rounded-full bg-white/25">
                  {items.length}
                </span>
              )}
            </TabsTrigger>
            <TabsTrigger value="APPROVED">Approved</TabsTrigger>
            <TabsTrigger value="REJECTED">Rejected</TabsTrigger>
            <TabsTrigger value="ALL">All Records</TabsTrigger>
          </TabsList>
        </Tabs>

        <div className="relative w-full md:w-[280px]">
          <Search className="w-3.5 h-3.5 text-tertiary-foreground absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
          <Input
            type="text"
            aria-label="Search verification submissions"
            placeholder="Search name, email, or ID number…"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-8.5 text-xs"
          />
        </div>
      </div>

      {loading ? (
        <Card className="py-16 text-center items-center gap-2.5">
          <RefreshCw className="w-5 h-5 animate-spin text-primary" />
          <p className="text-xs text-muted-foreground">Loading verification submissions…</p>
        </Card>
      ) : filteredItems.length === 0 ? (
        <Card className="py-16 text-center items-center gap-2">
          <div className="w-11 h-11 rounded-full bg-primary-soft border border-primary-border text-primary flex items-center justify-center">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <h3 className="font-display text-lg font-semibold text-foreground pt-1">
            {statusFilter === 'PENDING_REVIEW'
              ? 'Verification Queue Clear'
              : `No ${statusFilter.toLowerCase().replace('_', ' ')} records`}
          </h3>
          <p className="text-xs text-muted-foreground max-w-sm">
            {statusFilter === 'PENDING_REVIEW'
              ? 'Every submitted member identity has been reviewed.'
              : 'Switch status tabs or adjust your search query to inspect earlier records.'}
          </p>
        </Card>
      ) : (
        <div className="space-y-5">
          {filteredItems.map((item) => {
            const isApproved = item.verificationStatus === 'APPROVED';
            const isRejected = item.verificationStatus === 'REJECTED';
            const isPending = !isApproved && !isRejected;

            return (
              <Card key={item._id} className="p-5 sm:p-6">
                <div className="flex flex-col md:flex-row md:items-center justify-between gap-3 pb-4 border-b border-border">
                  <div className="flex items-start sm:items-center gap-3.5">
                    <Avatar className="h-10 w-10">
                      <AvatarFallback className="font-display text-sm">
                        {item.fullName ? item.fullName[0].toUpperCase() : 'M'}
                      </AvatarFallback>
                    </Avatar>
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <h3 className="text-base font-semibold text-foreground">{item.fullName}</h3>
                        <Badge variant={item.gender === 'FEMALE' ? 'info' : 'secondary'}>
                          {item.gender === 'FEMALE' ? 'Sister' : 'Brother'}
                        </Badge>
                        {isApproved && <Badge variant="success">Verified</Badge>}
                        {isRejected && <Badge variant="destructive">Rejected</Badge>}
                        {isPending && <Badge variant="warning">Pending Review</Badge>}
                      </div>

                      <div className="text-xs text-muted-foreground flex flex-wrap items-center gap-x-2.5 gap-y-1 mt-1">
                        <span>{item.email}</span>
                        {item.age && (
                          <span className="font-mono tabular-nums">· {item.age} yrs</span>
                        )}
                        {item.phoneNumber && (
                          <span className="font-mono tabular-nums">· {item.phoneNumber}</span>
                        )}
                        {(item.location || (item.city && item.city !== 'Not Set')) && (
                          <span>
                            ·{' '}
                            {item.location ||
                              `${item.city}${item.country && item.country !== 'Not Set' ? `, ${item.country}` : ''}`}
                          </span>
                        )}
                        {item.waliName && (
                          <span className="text-primary font-semibold">
                            · Wali: {item.waliName} ({item.waliRelationship || 'Guardian'})
                          </span>
                        )}
                      </div>
                    </div>
                  </div>

                  <div className="flex flex-wrap items-center gap-2 self-start md:self-auto">
                    <Badge variant="outline">{formatDocTypeLabel(item.idDocumentType)}</Badge>
                    <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-md bg-muted border border-border text-xs">
                      <span className="text-muted-foreground">ID Ref:</span>
                      <span className="font-mono font-semibold text-foreground tabular-nums">
                        {item.nidNumber || 'Submitted'}
                      </span>
                    </div>
                  </div>
                </div>

                {isRejected && item.rejectionReason && (
                  <div className="p-3 rounded-lg bg-destructive-soft border border-destructive-border flex items-start gap-2.5 text-xs text-destructive">
                    <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
                    <span>
                      <strong>Rejection Reason:</strong> {item.rejectionReason}
                    </span>
                  </div>
                )}

                {/* Forensic Inspection Tray (2-column for Passport, 3-column for License/State ID) */}
                <div
                  className={`p-3.5 rounded-lg bg-muted/65 border border-border grid grid-cols-1 gap-3.5 ${
                    item.idDocumentType === 'PASSPORT' && !item.nidBackImage
                      ? 'sm:grid-cols-2'
                      : 'sm:grid-cols-3'
                  }`}
                >
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between text-[11px] font-semibold text-muted-foreground px-0.5">
                      <span>
                        {item.idDocumentType === 'PASSPORT'
                          ? '1 · Passport Bio Page'
                          : '1 · ID Document Front'}
                      </span>
                      <FileText className="w-3.5 h-3.5" />
                    </div>
                    <button
                      type="button"
                      onClick={() => setSelectedImage(getImageUrl(item.nidFrontImage))}
                      className="image-frame aspect-4/3 w-full block cursor-pointer group focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                    >
                      <img
                        src={getImageUrl(item.nidFrontImage)}
                        alt={`${item.fullName || 'Member'} document front`}
                        className="w-full h-full object-cover transition-transform duration-200 ease-[var(--ease-out-craft)] group-hover:scale-[1.03]"
                        onError={(e) => {
                          (e.target as HTMLImageElement).src =
                            'https://images.unsplash.com/photo-1544717305-2782549b5136?w=600&h=400&fit=crop';
                        }}
                      />
                      <span className="absolute inset-0 bg-black/45 opacity-0 group-hover:opacity-100 flex items-center justify-center gap-1.5 text-white text-xs font-medium transition-opacity">
                        <Eye className="w-4 h-4" /> Zoom Photo
                      </span>
                    </button>
                  </div>

                  {!(item.idDocumentType === 'PASSPORT' && !item.nidBackImage) && (
                    <div className="space-y-1.5">
                      <div className="flex items-center justify-between text-[11px] font-semibold text-muted-foreground px-0.5">
                        <span>2 · ID Document Back</span>
                        <FileText className="w-3.5 h-3.5" />
                      </div>
                      <button
                        type="button"
                        onClick={() =>
                          setSelectedImage(getImageUrl(item.nidBackImage || item.nidFrontImage))
                        }
                        className="image-frame aspect-4/3 w-full block cursor-pointer group focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                      >
                        <img
                          src={getImageUrl(item.nidBackImage || item.nidFrontImage)}
                          alt={`${item.fullName || 'Member'} document back`}
                          className="w-full h-full object-cover transition-transform duration-200 ease-[var(--ease-out-craft)] group-hover:scale-[1.03]"
                          onError={(e) => {
                            (e.target as HTMLImageElement).src =
                              'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&h=400&fit=crop';
                          }}
                        />
                        <span className="absolute inset-0 bg-black/45 opacity-0 group-hover:opacity-100 flex items-center justify-center gap-1.5 text-white text-xs font-medium transition-opacity">
                          <Eye className="w-4 h-4" /> Zoom Photo
                        </span>
                      </button>
                    </div>
                  )}

                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between text-[11px] font-semibold text-primary px-0.5">
                      <span>
                        {item.idDocumentType === 'PASSPORT' && !item.nidBackImage
                          ? '2 · Live Gesture Selfie'
                          : '3 · Live Gesture Selfie'}
                      </span>
                      <UserCheck className="w-3.5 h-3.5" />
                    </div>
                    <button
                      type="button"
                      onClick={() => setSelectedImage(getImageUrl(item.liveSelfieImage))}
                      className="image-frame aspect-4/3 w-full block ring-2 ring-primary-border cursor-pointer group focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                    >
                      <img
                        src={getImageUrl(item.liveSelfieImage)}
                        alt={`${item.fullName || 'Member'} live selfie`}
                        className="w-full h-full object-cover transition-transform duration-200 ease-[var(--ease-out-craft)] group-hover:scale-[1.03]"
                        onError={(e) => {
                          (e.target as HTMLImageElement).src =
                            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop';
                        }}
                      />
                      <span className="absolute inset-0 bg-black/45 opacity-0 group-hover:opacity-100 flex items-center justify-center gap-1.5 text-white text-xs font-medium transition-opacity">
                        <Eye className="w-4 h-4" /> Zoom Photo
                      </span>
                    </button>
                  </div>
                </div>

                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pt-1">
                  <span className="text-xs text-muted-foreground tabular-nums">
                    {item.verificationSubmittedAt
                      ? `Submitted ${new Date(item.verificationSubmittedAt).toLocaleDateString()}`
                      : 'Identity submission'}
                    {item.verificationReviewedAt && (
                      <span>
                        {' '}
                        · Reviewed {new Date(item.verificationReviewedAt).toLocaleDateString()}
                      </span>
                    )}
                  </span>

                  <div className="flex flex-wrap items-center gap-2.5">
                    {!isRejected && (
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() => setRejectingItem(item)}
                        className="text-destructive border-destructive-border hover:bg-destructive-soft hover:text-destructive"
                      >
                        <X className="w-3.5 h-3.5" />
                        <span>{isApproved ? 'Revoke Verification' : 'Reject with Reason'}</span>
                      </Button>
                    )}

                    {!isApproved && (
                      <Button
                        size="sm"
                        variant="default"
                        onClick={() => handleApprove(item)}
                        isLoading={submitting}
                      >
                        <Check className="w-3.5 h-3.5" />
                        <span>{isRejected ? 'Re-Approve Identity' : 'Approve & Verify'}</span>
                      </Button>
                    )}

                    {isApproved && (
                      <Badge variant="success" className="py-1.5 px-3">
                        <CheckCircle2 /> Active Verified Member
                      </Badge>
                    )}
                  </div>
                </div>
              </Card>
            );
          })}
        </div>
      )}

      {/* shadcn/ui Rejection Dialog + Select */}
      <Dialog open={!!rejectingItem} onOpenChange={(open) => !open && setRejectingItem(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Reject Identity Verification</DialogTitle>
            <DialogDescription>
              The member will receive your feedback in the HalalSwipe app and be prompted to upload clearer images.
            </DialogDescription>
          </DialogHeader>

          <div className="space-y-4">
            <div className="space-y-1.5">
              <Label>Reason for Rejection</Label>
              <Select value={rejectionReason} onValueChange={setRejectionReason}>
                <SelectTrigger aria-label="Select rejection reason">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {REJECTION_OPTIONS.map((opt) => (
                    <SelectItem key={opt.value} value={opt.value}>
                      {opt.label}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>

            {rejectionReason === 'Other' && (
              <div className="space-y-1.5">
                <Label htmlFor="custom-rejection-note">Custom Feedback</Label>
                <Textarea
                  id="custom-rejection-note"
                  rows={3}
                  value={customNote}
                  onChange={(e) => setCustomNote(e.target.value)}
                  placeholder="Write specific instructions for the member…"
                  className="text-xs"
                />
              </div>
            )}
          </div>

          <DialogFooter>
            <Button size="sm" variant="ghost" onClick={() => setRejectingItem(null)}>
              Cancel
            </Button>
            <Button
              size="sm"
              variant="destructive"
              isLoading={submitting}
              onClick={handleConfirmReject}
            >
              Confirm Rejection
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Full-Resolution Document Preview Dialog */}
      <Dialog open={!!selectedImage} onOpenChange={(open) => !open && setSelectedImage(null)}>
        <DialogContent className="max-w-2xl">
          <DialogHeader>
            <DialogTitle>Document Full Preview</DialogTitle>
            <DialogDescription>High-resolution verification media inspection</DialogDescription>
          </DialogHeader>
          {selectedImage && (
            <div className="max-h-[72vh] flex items-center justify-center overflow-hidden rounded-lg bg-black">
              <img
                src={selectedImage}
                alt="Zoom preview"
                className="max-h-[72vh] w-auto object-contain"
              />
            </div>
          )}
        </DialogContent>
      </Dialog>
    </div>
  );
}
