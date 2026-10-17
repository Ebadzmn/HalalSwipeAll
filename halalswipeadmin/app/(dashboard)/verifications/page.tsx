'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/common/Card';
import { Button } from '@/components/common/Button';
import { Badge } from '@/components/common/Badge';
import { Modal } from '@/components/common/Modal';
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
  Users,
  Clock,
  CheckCircle2,
  XCircle,
} from 'lucide-react';
import { APP_CONFIG } from '@/lib/constants/config';

// Helper to resolve images (handles local IP from app, relative uploads, or external URLs)
const getImageUrl = (url?: string, fallback = 'https://images.unsplash.com/photo-1544717305-2782549b5136?w=600&h=400&fit=crop') => {
  if (!url || typeof url !== 'string' || url.trim() === '') return fallback;

  // Extract base URL of backend (default http://localhost:5000)
  const backendBase = (APP_CONFIG.apiUrl || 'http://localhost:5000/api/v1').replace(/\/api\/v1\/?$/, '');

  // If path is a local uploads URL with device IP (like http://10.10.7.39:5000/uploads/...)
  if (url.includes('/uploads/')) {
    const filename = url.split('/uploads/').pop();
    if (filename) {
      return `${backendBase}/uploads/${filename}`;
    }
  }

  // If it's a relative path
  if (url.startsWith('/uploads/')) {
    return `${backendBase}${url}`;
  }

  return url;
};

export default function VerificationsPage() {
  const [items, setItems] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<'PENDING_REVIEW' | 'APPROVED' | 'REJECTED' | 'ALL'>('PENDING_REVIEW');
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedImage, setSelectedImage] = useState<string | null>(null);
  const [rejectingItem, setRejectingItem] = useState<any | null>(null);
  const [rejectionReason, setRejectionReason] = useState('NID photo is blurry or unreadable');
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
    const finalReason = rejectionReason === 'Other' ? (customNote.trim() || 'Verification documents could not be validated.') : rejectionReason;
    try {
      await userService.reviewVerification(targetId, 'REJECTED', finalReason);
      if (statusFilter === 'PENDING_REVIEW') {
        setItems((prev) => prev.filter((i) => (i.userId || i._id) !== targetId));
      } else {
        setItems((prev) =>
          prev.map((i) =>
            (i.userId || i._id) === targetId
              ? { ...i, verificationStatus: 'REJECTED', isVerified: false, rejectionReason: finalReason }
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
    <div className="space-y-6 animate-in fade-in duration-200">
      {/* Page Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-white flex items-center gap-2.5">
            <ShieldCheck className="w-6 h-6 text-emerald-500" />
            NID & Live Selfie Identity Verification
          </h1>
          <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
            Review live identity submissions from mobile app users before approving profile discovery.
          </p>
        </div>

        <Button size="sm" variant="outline" onClick={() => loadData(statusFilter)} className="gap-2">
          <RefreshCw className="w-4 h-4" /> Refresh
        </Button>
      </div>

      {/* Filter Tabs & Search Bar */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 bg-white dark:bg-slate-900 p-3 rounded-2xl border border-slate-200/80 dark:border-slate-800 shadow-xs">
        {/* Status Filters */}
        <div className="flex items-center gap-1.5 overflow-x-auto">
          <button
            onClick={() => setStatusFilter('PENDING_REVIEW')}
            className={`px-3.5 py-1.5 rounded-xl text-xs font-semibold flex items-center gap-2 transition-colors cursor-pointer ${
              statusFilter === 'PENDING_REVIEW'
                ? 'bg-amber-500 text-white shadow-xs'
                : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800'
            }`}
          >
            <Clock className="w-3.5 h-3.5" />
            Pending Review
            {statusFilter === 'PENDING_REVIEW' && items.length > 0 && (
              <span className="bg-amber-700/40 text-white text-[10px] px-1.5 py-0.2 rounded-full font-bold">
                {items.length}
              </span>
            )}
          </button>

          <button
            onClick={() => setStatusFilter('APPROVED')}
            className={`px-3.5 py-1.5 rounded-xl text-xs font-semibold flex items-center gap-2 transition-colors cursor-pointer ${
              statusFilter === 'APPROVED'
                ? 'bg-emerald-600 text-white shadow-xs'
                : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800'
            }`}
          >
            <CheckCircle2 className="w-3.5 h-3.5" />
            Approved
          </button>

          <button
            onClick={() => setStatusFilter('REJECTED')}
            className={`px-3.5 py-1.5 rounded-xl text-xs font-semibold flex items-center gap-2 transition-colors cursor-pointer ${
              statusFilter === 'REJECTED'
                ? 'bg-rose-600 text-white shadow-xs'
                : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800'
            }`}
          >
            <XCircle className="w-3.5 h-3.5" />
            Rejected
          </button>

          <button
            onClick={() => setStatusFilter('ALL')}
            className={`px-3.5 py-1.5 rounded-xl text-xs font-semibold flex items-center gap-2 transition-colors cursor-pointer ${
              statusFilter === 'ALL'
                ? 'bg-slate-800 text-white shadow-xs'
                : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800'
            }`}
          >
            <Users className="w-3.5 h-3.5" />
            All Records
          </button>
        </div>

        {/* Search Field */}
        <div className="relative min-w-[260px]">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-2.5" />
          <input
            type="text"
            placeholder="Search name, email, NID..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full pl-9 pr-4 py-1.5 text-xs bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl text-slate-900 dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-emerald-500/20"
          />
        </div>
      </div>

      {/* Main Content */}
      {loading ? (
        <Card className="text-center py-16 text-slate-400">
          <RefreshCw className="w-6 h-6 animate-spin mx-auto text-emerald-500 mb-2" />
          Loading verification requests from database...
        </Card>
      ) : filteredItems.length === 0 ? (
        <Card className="text-center py-16">
          <ShieldCheck className="w-12 h-12 text-emerald-500 mx-auto opacity-40" />
          <h3 className="text-lg font-semibold text-slate-800 dark:text-slate-200 mt-3">
            {statusFilter === 'PENDING_REVIEW'
              ? 'Queue is Clear!'
              : `No ${statusFilter.toLowerCase().replace('_', ' ')} records found`}
          </h3>
          <p className="text-sm text-slate-400 mt-1 max-w-md mx-auto">
            {statusFilter === 'PENDING_REVIEW'
              ? 'No member profiles waiting for identity approval right now.'
              : 'Try selecting another status tab or refreshing the list.'}
          </p>
        </Card>
      ) : (
        <div className="grid grid-cols-1 gap-6">
          {filteredItems.map((item) => {
            const isApproved = item.verificationStatus === 'APPROVED';
            const isRejected = item.verificationStatus === 'REJECTED';
            const isPending = !isApproved && !isRejected;

            return (
              <Card
                key={item._id}
                className={`space-y-5 border-l-4 ${
                  isApproved
                    ? 'border-l-emerald-500'
                    : isRejected
                    ? 'border-l-rose-500'
                    : 'border-l-amber-500'
                }`}
              >
                {/* User Header Details */}
                <div className="flex flex-col md:flex-row md:items-center justify-between gap-3 pb-3 border-b border-slate-100 dark:border-slate-800">
                  <div className="flex items-center gap-3">
                    <div
                      className={`w-11 h-11 rounded-full flex items-center justify-center font-bold text-lg ${
                        isApproved
                          ? 'bg-emerald-100 text-emerald-600 dark:bg-emerald-950 dark:text-emerald-400'
                          : isRejected
                          ? 'bg-rose-100 text-rose-600 dark:bg-rose-950 dark:text-rose-400'
                          : 'bg-amber-100 text-amber-700 dark:bg-amber-950 dark:text-amber-400'
                      }`}
                    >
                      {item.fullName ? item.fullName[0].toUpperCase() : 'U'}
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="font-bold text-slate-900 dark:text-white text-base">
                          {item.fullName}
                        </h3>
                        <Badge variant={item.gender === 'FEMALE' ? 'info' : 'neutral'}>
                          {item.gender}
                        </Badge>
                        {isApproved && (
                          <Badge variant="success">Verified & Approved</Badge>
                        )}
                        {isRejected && (
                          <Badge variant="danger">Rejected</Badge>
                        )}
                        {isPending && (
                          <Badge variant="warning">Pending Review</Badge>
                        )}
                      </div>
                      <div className="text-xs text-slate-400 flex items-center gap-3 mt-0.5">
                        <span>{item.email}</span>
                        {item.phoneNumber && <span>• {item.phoneNumber}</span>}
                        {item.city && item.city !== 'Not Set' && <span>• {item.city}, {item.country}</span>}
                        {item.waliName && (
                          <span className="text-emerald-600 dark:text-emerald-400 font-medium">
                            • Wali: {item.waliName} ({item.waliRelationship || 'Guardian'})
                          </span>
                        )}
                      </div>
                    </div>
                  </div>

                  <div className="flex items-center gap-2">
                    <span className="text-xs text-slate-400 bg-slate-100 dark:bg-slate-800 px-3 py-1 rounded-lg">
                      NID / Smart Card:{' '}
                      <strong className="text-slate-800 dark:text-slate-200">
                        {item.nidNumber || 'Submitted'}
                      </strong>
                    </span>
                  </div>
                </div>

                {/* Rejection Note if already rejected */}
                {isRejected && item.rejectionReason && (
                  <div className="p-3 bg-rose-50 dark:bg-rose-950/30 border border-rose-200 dark:border-rose-900 rounded-xl flex items-center gap-2.5 text-xs text-rose-700 dark:text-rose-300">
                    <AlertCircle className="w-4 h-4 text-rose-500 shrink-0" />
                    <span>
                      <strong>Rejection Reason:</strong> {item.rejectionReason}
                    </span>
                  </div>
                )}

                {/* Document Side-by-Side Comparison */}
                <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                  {/* 1. NID Front */}
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between text-xs font-semibold text-slate-500 uppercase">
                      <span>NID / Passport Front</span>
                      <FileText className="w-3.5 h-3.5 text-slate-400" />
                    </div>
                    <div
                      onClick={() => setSelectedImage(getImageUrl(item.nidFrontImage))}
                      className="aspect-4/3 rounded-xl bg-slate-100 dark:bg-slate-800 overflow-hidden border border-slate-200 dark:border-slate-700 cursor-pointer relative group"
                    >
                      <img
                        src={getImageUrl(item.nidFrontImage)}
                        alt="NID Front"
                        className="w-full h-full object-cover transition-transform group-hover:scale-105"
                        onError={(e) => {
                          (e.target as HTMLImageElement).src =
                            'https://images.unsplash.com/photo-1544717305-2782549b5136?w=600&h=400&fit=crop';
                        }}
                      />
                      <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 flex items-center justify-center text-white transition-opacity">
                        <Eye className="w-5 h-5 mr-1" /> Zoom Photo
                      </div>
                    </div>
                  </div>

                  {/* 2. NID Back */}
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between text-xs font-semibold text-slate-500 uppercase">
                      <span>NID Card Back</span>
                      <FileText className="w-3.5 h-3.5 text-slate-400" />
                    </div>
                    <div
                      onClick={() => setSelectedImage(getImageUrl(item.nidBackImage || item.nidFrontImage))}
                      className="aspect-4/3 rounded-xl bg-slate-100 dark:bg-slate-800 overflow-hidden border border-slate-200 dark:border-slate-700 cursor-pointer relative group"
                    >
                      <img
                        src={getImageUrl(item.nidBackImage || item.nidFrontImage)}
                        alt="NID Back"
                        className="w-full h-full object-cover transition-transform group-hover:scale-105"
                        onError={(e) => {
                          (e.target as HTMLImageElement).src =
                            'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&h=400&fit=crop';
                        }}
                      />
                      <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 flex items-center justify-center text-white transition-opacity">
                        <Eye className="w-5 h-5 mr-1" /> Zoom Photo
                      </div>
                    </div>
                  </div>

                  {/* 3. Live Gesture Selfie */}
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between text-xs font-semibold text-emerald-600 dark:text-emerald-400 uppercase">
                      <span>Live Gesture Selfie</span>
                      <UserCheck className="w-3.5 h-3.5 text-emerald-500" />
                    </div>
                    <div
                      onClick={() => setSelectedImage(getImageUrl(item.liveSelfieImage))}
                      className="aspect-4/3 rounded-xl bg-emerald-50 dark:bg-emerald-950/30 overflow-hidden border-2 border-emerald-500/50 cursor-pointer relative group"
                    >
                      <img
                        src={getImageUrl(item.liveSelfieImage)}
                        alt="Live Selfie"
                        className="w-full h-full object-cover transition-transform group-hover:scale-105"
                        onError={(e) => {
                          (e.target as HTMLImageElement).src =
                            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop';
                        }}
                      />
                      <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 flex items-center justify-center text-white transition-opacity">
                        <Eye className="w-5 h-5 mr-1" /> Zoom Photo
                      </div>
                    </div>
                  </div>
                </div>

                {/* Actions Bar */}
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pt-3 border-t border-slate-100 dark:border-slate-800">
                  <span className="text-xs text-slate-400">
                    {item.verificationSubmittedAt
                      ? `Submitted on ${new Date(item.verificationSubmittedAt).toLocaleDateString()}`
                      : 'Verification Request'}
                    {item.verificationReviewedAt && (
                      <span className="ml-2 font-medium text-slate-500">
                        • Reviewed on {new Date(item.verificationReviewedAt).toLocaleDateString()}
                      </span>
                    )}
                  </span>

                  <div className="flex items-center gap-3">
                    {/* If Pending or Approved, allow rejecting with reason */}
                    {!isRejected && (
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() => setRejectingItem(item)}
                        className="text-rose-600 hover:bg-rose-50 border-rose-200 dark:border-rose-900"
                      >
                        <X className="w-4 h-4 mr-1.5" />
                        {isApproved ? 'Revoke / Reject' : 'Reject with Reason'}
                      </Button>
                    )}

                    {/* If Pending or Rejected, allow approving */}
                    {!isApproved && (
                      <Button
                        size="sm"
                        variant="success"
                        onClick={() => handleApprove(item)}
                        isLoading={submitting}
                        className="gap-1.5"
                      >
                        <Check className="w-4 h-4" />
                        {isRejected ? 'Re-Approve Profile' : 'Approve & Grant Verified Badge'}
                      </Button>
                    )}

                    {isApproved && (
                      <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-emerald-600 dark:text-emerald-400 bg-emerald-50 dark:bg-emerald-950/40 px-3 py-1.5 rounded-xl border border-emerald-200 dark:border-emerald-800">
                        <CheckCircle2 className="w-4 h-4" />
                        Active Verified Member
                      </span>
                    )}
                  </div>
                </div>
              </Card>
            );
          })}
        </div>
      )}

      {/* Rejection Modal Dialog */}
      <Modal
        isOpen={!!rejectingItem}
        onClose={() => setRejectingItem(null)}
        title="Reject Identity Verification"
        maxWidth="md"
      >
        <div className="space-y-4">
          <p className="text-xs text-slate-500">
            Please specify why this verification is being rejected. The user will be notified in the HalalSwipe app and prompted to submit clear photos.
          </p>

          <div className="space-y-2">
            <label className="block text-xs font-semibold text-slate-700 dark:text-slate-300">
              Select Reason
            </label>
            <select
              value={rejectionReason}
              onChange={(e) => setRejectionReason(e.target.value)}
              className="w-full px-3 py-2 text-sm bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl text-slate-800 dark:text-slate-100"
            >
              <option value="NID photo is blurry or unreadable">NID photo is blurry or unreadable</option>
              <option value="Face in live selfie does not match NID card photo">
                Face in live selfie does not match NID card photo
              </option>
              <option value="Invalid or expired identification document">
                Invalid or expired identification document
              </option>
              <option value="Back side of NID card was missing or invalid">
                Back side of NID card was missing or invalid
              </option>
              <option value="Other">Other (Custom note)</option>
            </select>
          </div>

          {rejectionReason === 'Other' && (
            <div>
              <label className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1">
                Custom Rejection Message
              </label>
              <textarea
                rows={3}
                value={customNote}
                onChange={(e) => setCustomNote(e.target.value)}
                placeholder="Write specific feedback for the user..."
                className="w-full px-3 py-2 text-sm bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl text-slate-800 dark:text-slate-100"
              />
            </div>
          )}

          <div className="flex items-center justify-end gap-2 pt-3 border-t border-slate-100 dark:border-slate-800">
            <Button size="sm" variant="ghost" onClick={() => setRejectingItem(null)}>
              Cancel
            </Button>
            <Button
              size="sm"
              variant="danger"
              isLoading={submitting}
              onClick={handleConfirmReject}
            >
              Confirm Rejection
            </Button>
          </div>
        </div>
      </Modal>

      {/* Image Zoom Modal */}
      <Modal
        isOpen={!!selectedImage}
        onClose={() => setSelectedImage(null)}
        title="Document Full Preview"
        maxWidth="2xl"
      >
        {selectedImage && (
          <div className="max-h-[70vh] flex items-center justify-center overflow-hidden rounded-xl bg-black">
            <img
              src={selectedImage}
              alt="Zoom Preview"
              className="max-h-[70vh] w-auto object-contain"
            />
          </div>
        )}
      </Modal>
    </div>
  );
}
