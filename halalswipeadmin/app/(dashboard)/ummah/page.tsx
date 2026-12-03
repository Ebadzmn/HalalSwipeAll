'use client';

import React, { useEffect, useState } from 'react';
import { Card } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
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
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { ummahService } from '@/lib/services/ummah.service';
import { UmmahPost, UmmahResource } from '@/lib/types';
import {
  Trash2,
  Plus,
  BookOpen,
  MessageSquare,
  RefreshCw,
  Search,
  AlertTriangle,
  CheckCircle,
} from 'lucide-react';

const GUIDE_CATEGORIES = [
  'Halal Marriage',
  'Wali & Family',
  'Deen & Practice',
  'Islamic Jurisprudence',
  'Reverts Support',
];

export default function UmmahPage() {
  const [activeTab, setActiveTab] = useState<'posts' | 'resources'>('posts');
  const [posts, setPosts] = useState<UmmahPost[]>([]);
  const [resources, setResources] = useState<UmmahResource[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchQuery, setSearchQuery] = useState('');

  const [postToDelete, setPostToDelete] = useState<UmmahPost | null>(null);
  const [resourceToDelete, setResourceToDelete] = useState<UmmahResource | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);

  const [createGuideOpen, setCreateGuideOpen] = useState(false);
  const [guideTitle, setGuideTitle] = useState('');
  const [guideCategory, setGuideCategory] = useState('Halal Marriage');
  const [guideReadTime, setGuideReadTime] = useState('5 min read');
  const [guideAuthor, setGuideAuthor] = useState('HalalSwipe Editorial');
  const [guideContent, setGuideContent] = useState('');
  const [creatingGuide, setCreatingGuide] = useState(false);

  const [notification, setNotification] = useState<{
    type: 'success' | 'error';
    message: string;
  } | null>(null);

  const notify = (type: 'success' | 'error', message: string) => {
    setNotification({ type, message });
    setTimeout(() => setNotification(null), 3500);
  };

  const loadData = async () => {
    setLoading(true);
    try {
      const [realPosts, realResources] = await Promise.all([
        ummahService.getPosts(),
        ummahService.getResources(),
      ]);
      setPosts(realPosts);
      setResources(realResources);
    } catch {
      notify('error', 'Failed to load community posts and guides.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, []);

  const handleConfirmDeletePost = async () => {
    if (!postToDelete) return;
    setIsDeleting(true);
    try {
      await ummahService.deletePost(postToDelete._id);
      setPosts((prev) => prev.filter((p) => p._id !== postToDelete._id));
      setPostToDelete(null);
      notify('success', 'Community discussion post removed.');
    } catch (err: any) {
      notify('error', err.response?.data?.message || 'Failed to remove post.');
    } finally {
      setIsDeleting(false);
    }
  };

  const handleConfirmDeleteResource = async () => {
    if (!resourceToDelete) return;
    setIsDeleting(true);
    try {
      await ummahService.deleteResource(resourceToDelete._id);
      setResources((prev) => prev.filter((r) => r._id !== resourceToDelete._id));
      setResourceToDelete(null);
      notify('success', 'Marriage guide removed.');
    } catch (err: any) {
      notify('error', err.response?.data?.message || 'Failed to remove guide.');
    } finally {
      setIsDeleting(false);
    }
  };

  const handleCreateGuide = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!guideTitle.trim() || !guideContent.trim()) return;
    setCreatingGuide(true);
    try {
      const created = await ummahService.createResource({
        title: guideTitle.trim(),
        category: guideCategory,
        readTime: guideReadTime.trim() || '5 min read',
        author: guideAuthor.trim() || 'HalalSwipe Editorial',
        content: guideContent.trim(),
        isPublished: true,
      });
      setResources((prev) => [created, ...prev]);
      setCreateGuideOpen(false);
      setGuideTitle('');
      setGuideContent('');
      notify('success', 'New marriage guide published.');
    } catch (err: any) {
      notify('error', err.response?.data?.message || 'Failed to publish guide.');
    } finally {
      setCreatingGuide(false);
    }
  };

  const filteredPosts = posts.filter((post) => {
    if (!searchQuery.trim()) return true;
    const q = searchQuery.toLowerCase();
    const authorName =
      typeof post.userId === 'object'
        ? `${(post.userId as any)?.fullName || ''} ${(post.userId as any)?.email || ''}`
        : '';
    return (
      post.title.toLowerCase().includes(q) ||
      post.content.toLowerCase().includes(q) ||
      post.category.toLowerCase().includes(q) ||
      authorName.toLowerCase().includes(q)
    );
  });

  const filteredResources = resources.filter((res) => {
    if (!searchQuery.trim()) return true;
    const q = searchQuery.toLowerCase();
    return (
      res.title.toLowerCase().includes(q) ||
      res.category.toLowerCase().includes(q) ||
      res.author.toLowerCase().includes(q)
    );
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
        <div>
          <div className="text-[11px] font-semibold uppercase tracking-[0.08em] text-primary">
            Community Hub
          </div>
          <h1 className="text-[26px] leading-[1.2] font-bold tracking-[-0.02em] text-foreground mt-1">
            Ummah Community & Guides
          </h1>
          <p className="text-sm text-muted-foreground mt-1">
            Moderate live community discussions and publish Islamic marriage guides.
          </p>
        </div>

        <div className="flex items-center gap-2">
          <Button size="sm" variant="outline" onClick={loadData}>
            <RefreshCw className="w-3.5 h-3.5" />
            <span>Refresh</span>
          </Button>
          {activeTab === 'resources' && (
            <Button size="sm" onClick={() => setCreateGuideOpen(true)}>
              <Plus className="w-3.5 h-3.5" />
              <span>Add New Guide</span>
            </Button>
          )}
        </div>
      </div>

      <Tabs
        value={activeTab}
        onValueChange={(v) => setActiveTab(v as 'posts' | 'resources')}
        className="space-y-5"
      >
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
          <TabsList>
            <TabsTrigger value="posts">
              <MessageSquare className="w-3.5 h-3.5" />
              <span>Forum Discussions ({posts.length})</span>
            </TabsTrigger>
            <TabsTrigger value="resources">
              <BookOpen className="w-3.5 h-3.5" />
              <span>Articles & Guides ({resources.length})</span>
            </TabsTrigger>
          </TabsList>

          <div className="relative w-full md:w-[280px]">
            <Search className="w-3.5 h-3.5 text-tertiary-foreground absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
            <Input
              type="text"
              aria-label="Search community content"
              placeholder={
                activeTab === 'posts'
                  ? 'Search discussions or authors…'
                  : 'Search guides or categories…'
              }
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="pl-8.5 text-xs"
            />
          </div>
        </div>

        <TabsContent value="posts">
          {loading ? (
            <Card className="py-14 text-center items-center gap-2 text-xs text-muted-foreground">
              <RefreshCw className="w-5 h-5 animate-spin text-primary" />
              <span>Loading real community discussions…</span>
            </Card>
          ) : filteredPosts.length === 0 ? (
            <Card className="py-14 text-center items-center gap-2">
              <div className="w-10 h-10 rounded-full bg-primary-soft border border-primary-border text-primary flex items-center justify-center">
                <MessageSquare className="w-4.5 h-4.5" />
              </div>
              <h3 className="text-base font-semibold text-foreground pt-1">
                No Community Discussions Found
              </h3>
              <p className="text-xs text-muted-foreground max-w-sm">
                Real posts created by members in the mobile app will appear here automatically.
              </p>
            </Card>
          ) : (
            <div className="space-y-3">
              {filteredPosts.map((post) => {
                const authorObj =
                  typeof post.userId === 'object' && post.userId !== null
                    ? (post.userId as any)
                    : null;
                const authorDisplay = authorObj?.fullName
                  ? `${authorObj.fullName} (${authorObj.email})`
                  : authorObj?.email || 'Community Member';

                return (
                  <Card
                    key={post._id}
                    interactive
                    className="flex-col sm:flex-row sm:items-center justify-between gap-4 p-5"
                  >
                    <div className="space-y-1.5 min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <Badge variant="success">{post.category || 'General'}</Badge>
                        {post.isAnonymous && (
                          <Badge variant="warning">Posted Anonymously</Badge>
                        )}
                        <span className="text-xs text-muted-foreground">
                          by <strong className="text-foreground font-medium">{authorDisplay}</strong>
                        </span>
                        <span className="text-[11px] text-tertiary-foreground font-mono tabular-nums">
                          · {new Date(post.createdAt).toLocaleDateString()}
                        </span>
                      </div>
                      <h3 className="font-semibold text-foreground text-sm">{post.title}</h3>
                      <p className="text-xs text-muted-foreground line-clamp-2 leading-relaxed">
                        {post.content}
                      </p>
                      <div className="flex items-center gap-4 text-xs text-muted-foreground font-mono tabular-nums pt-0.5">
                        <span>{post.likesCount || 0} likes</span>
                        <span>{post.commentsCount || 0} comments</span>
                      </div>
                    </div>

                    <Button
                      size="sm"
                      variant="outline"
                      onClick={() => setPostToDelete(post)}
                      className="text-destructive border-destructive-border hover:bg-destructive-soft hover:text-destructive self-start sm:self-center shrink-0"
                    >
                      <Trash2 className="w-3.5 h-3.5" />
                      <span>Remove</span>
                    </Button>
                  </Card>
                );
              })}
            </div>
          )}
        </TabsContent>

        <TabsContent value="resources">
          {loading ? (
            <Card className="py-14 text-center items-center gap-2 text-xs text-muted-foreground">
              <RefreshCw className="w-5 h-5 animate-spin text-primary" />
              <span>Loading published guides…</span>
            </Card>
          ) : filteredResources.length === 0 ? (
            <Card className="py-14 text-center items-center gap-2">
              <div className="w-10 h-10 rounded-full bg-primary-soft border border-primary-border text-primary flex items-center justify-center">
                <BookOpen className="w-4.5 h-4.5" />
              </div>
              <h3 className="text-base font-semibold text-foreground pt-1">
                No Published Guides Yet
              </h3>
              <p className="text-xs text-muted-foreground max-w-sm">
                Click &ldquo;Add New Guide&rdquo; to publish Islamic marriage & Wali guidance for the mobile app.
              </p>
            </Card>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {filteredResources.map((res) => (
                <Card key={res._id} interactive className="p-5 justify-between gap-4">
                  <div className="space-y-2">
                    <div className="flex items-center justify-between gap-2">
                      <Badge variant="success">{res.category || 'Published'}</Badge>
                      <span className="text-xs text-muted-foreground font-mono tabular-nums">
                        {res.readTime || '5 min read'}
                      </span>
                    </div>
                    <h3 className="text-base font-semibold text-foreground leading-snug">
                      {res.title}
                    </h3>
                    <p className="text-xs text-muted-foreground line-clamp-2 leading-relaxed">
                      {res.content}
                    </p>
                  </div>
                  <div className="pt-3 border-t border-border flex items-center justify-between text-xs text-muted-foreground">
                    <span>{res.author || 'HalalSwipe Editorial'}</span>
                    <Button
                      size="sm"
                      variant="ghost"
                      onClick={() => setResourceToDelete(res)}
                      className="text-destructive hover:bg-destructive-soft hover:text-destructive h-7 px-2"
                    >
                      <Trash2 className="w-3.5 h-3.5" />
                      <span>Delete</span>
                    </Button>
                  </div>
                </Card>
              ))}
            </div>
          )}
        </TabsContent>
      </Tabs>

      {/* Delete Post Dialog */}
      <Dialog
        open={!!postToDelete}
        onOpenChange={(open) => !open && !isDeleting && setPostToDelete(null)}
      >
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Remove Community Post</DialogTitle>
            <DialogDescription>
              This permanently removes the post and its replies from the mobile app.
            </DialogDescription>
          </DialogHeader>
          {postToDelete && (
            <div className="p-3 rounded-lg bg-muted border border-border text-xs">
              <span className="text-muted-foreground block">Post Title</span>
              <span className="font-semibold text-foreground mt-0.5 block">
                {postToDelete.title}
              </span>
            </div>
          )}
          <DialogFooter>
            <Button
              size="sm"
              variant="ghost"
              disabled={isDeleting}
              onClick={() => setPostToDelete(null)}
            >
              Cancel
            </Button>
            <Button
              size="sm"
              variant="destructive"
              isLoading={isDeleting}
              onClick={handleConfirmDeletePost}
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>Yes, Remove Post</span>
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Delete Resource Dialog */}
      <Dialog
        open={!!resourceToDelete}
        onOpenChange={(open) => !open && !isDeleting && setResourceToDelete(null)}
      >
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Delete Marriage Guide</DialogTitle>
            <DialogDescription>
              This removes the guide from the Ummah Knowledge Hub.
            </DialogDescription>
          </DialogHeader>
          {resourceToDelete && (
            <div className="p-3 rounded-lg bg-muted border border-border text-xs">
              <span className="text-muted-foreground block">Guide Title</span>
              <span className="font-semibold text-foreground mt-0.5 block">
                {resourceToDelete.title}
              </span>
            </div>
          )}
          <DialogFooter>
            <Button
              size="sm"
              variant="ghost"
              disabled={isDeleting}
              onClick={() => setResourceToDelete(null)}
            >
              Cancel
            </Button>
            <Button
              size="sm"
              variant="destructive"
              isLoading={isDeleting}
              onClick={handleConfirmDeleteResource}
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>Yes, Delete Guide</span>
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Create New Guide Dialog */}
      <Dialog open={createGuideOpen} onOpenChange={setCreateGuideOpen}>
        <DialogContent className="max-w-lg">
          <DialogHeader>
            <DialogTitle>Publish Marriage Guide</DialogTitle>
            <DialogDescription>
              Add a curated article to the Ummah Knowledge Hub.
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleCreateGuide} className="space-y-4">
            <div className="space-y-1.5">
              <Label htmlFor="guide-title">Title</Label>
              <Input
                id="guide-title"
                required
                value={guideTitle}
                onChange={(e) => setGuideTitle(e.target.value)}
                placeholder="e.g. Preparing for the First Supervised Family Meeting"
              />
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1.5">
                <Label>Category</Label>
                <Select value={guideCategory} onValueChange={setGuideCategory}>
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {GUIDE_CATEGORIES.map((cat) => (
                      <SelectItem key={cat} value={cat}>
                        {cat}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="guide-readtime">Read Time</Label>
                <Input
                  id="guide-readtime"
                  value={guideReadTime}
                  onChange={(e) => setGuideReadTime(e.target.value)}
                  placeholder="5 min read"
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="guide-author">Author</Label>
              <Input
                id="guide-author"
                value={guideAuthor}
                onChange={(e) => setGuideAuthor(e.target.value)}
                placeholder="HalalSwipe Editorial"
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="guide-content">Article Content</Label>
              <Textarea
                id="guide-content"
                required
                rows={5}
                value={guideContent}
                onChange={(e) => setGuideContent(e.target.value)}
                placeholder="Write clear, authentic Islamic guidance…"
                className="text-xs"
              />
            </div>

            <DialogFooter>
              <Button
                type="button"
                size="sm"
                variant="ghost"
                onClick={() => setCreateGuideOpen(false)}
              >
                Cancel
              </Button>
              <Button type="submit" size="sm" isLoading={creatingGuide}>
                Publish Guide
              </Button>
            </DialogFooter>
          </form>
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
