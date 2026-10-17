'use client';

import React, { useState } from 'react';
import { Card } from '@/components/common/Card';
import { Button } from '@/components/common/Button';
import { Badge } from '@/components/common/Badge';
import { Trash2, Plus, BookOpen, MessageSquare, ShieldAlert } from 'lucide-react';

export default function UmmahPage() {
  const [activeTab, setActiveTab] = useState<'posts' | 'resources'>('posts');

  const [posts, setPosts] = useState([
    {
      id: 'p1',
      title: 'Advice needed on dealing with cultural differences in family meetings',
      author: 'Brother_99',
      category: 'Halal Marriage',
      likes: 18,
      comments: 7,
      status: 'ACTIVE',
    },
    {
      id: 'p2',
      title: 'Question regarding Mehr requirements according to Hanafi Fiqh',
      author: 'Revert_Seeker',
      category: 'Islamic Jurisprudence',
      likes: 24,
      comments: 12,
      status: 'ACTIVE',
    },
  ]);

  const [resources, setResources] = useState([
    {
      id: 'r1',
      title: 'The Role of a Wali in Islamic Marriage',
      readTime: '4 min read',
      author: 'HalalSwipe Editorial',
      isPublished: true,
    },
    {
      id: 'r2',
      title: 'Questions to Ask During the First Supervised Introduction',
      readTime: '6 min read',
      author: 'HalalSwipe Editorial',
      isPublished: true,
    },
  ]);

  const handleDeletePost = (id: string) => {
    setPosts((prev) => prev.filter((p) => p.id !== id));
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-white">
            Ummah Community & Knowledge Hub
          </h1>
          <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
            Moderate community discussions and manage curated Islamic marriage guides.
          </p>
        </div>

        {activeTab === 'resources' && (
          <Button size="sm" className="gap-2">
            <Plus className="w-4 h-4" /> Add New Guide
          </Button>
        )}
      </div>

      {/* Tabs */}
      <div className="flex items-center gap-2 border-b border-slate-200 dark:border-slate-800 pb-2">
        <button
          onClick={() => setActiveTab('posts')}
          className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium transition-all ${
            activeTab === 'posts'
              ? 'bg-slate-900 dark:bg-white text-white dark:text-slate-950 font-bold'
              : 'text-slate-500 hover:text-slate-800 dark:hover:text-white'
          }`}
        >
          <MessageSquare className="w-4 h-4" /> Forum Discussions
        </button>
        <button
          onClick={() => setActiveTab('resources')}
          className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium transition-all ${
            activeTab === 'resources'
              ? 'bg-slate-900 dark:bg-white text-white dark:text-slate-950 font-bold'
              : 'text-slate-500 hover:text-slate-800 dark:hover:text-white'
          }`}
        >
          <BookOpen className="w-4 h-4" /> Articles & Guides
        </button>
      </div>

      {/* Content */}
      {activeTab === 'posts' ? (
        <div className="space-y-3">
          {posts.map((post) => (
            <Card key={post.id} className="flex items-center justify-between p-4">
              <div className="space-y-1">
                <div className="flex items-center gap-2">
                  <Badge variant="neutral">{post.category}</Badge>
                  <span className="text-xs text-slate-400">By {post.author}</span>
                </div>
                <h4 className="font-semibold text-slate-900 dark:text-white text-sm">
                  {post.title}
                </h4>
                <div className="flex items-center gap-4 text-xs text-slate-400">
                  <span>{post.likes} Likes</span>
                  <span>{post.comments} Comments</span>
                </div>
              </div>

              <div className="flex items-center gap-2">
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => handleDeletePost(post.id)}
                  className="text-rose-600 hover:bg-rose-50 border-rose-200 dark:border-rose-900"
                >
                  <Trash2 className="w-4 h-4 mr-1" /> Remove
                </Button>
              </div>
            </Card>
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {resources.map((res) => (
            <Card key={res.id} className="p-5 flex flex-col justify-between">
              <div className="space-y-2">
                <Badge variant="success">Published</Badge>
                <h4 className="font-bold text-slate-900 dark:text-white">{res.title}</h4>
                <p className="text-xs text-slate-400">
                  {res.readTime} • Written by {res.author}
                </p>
              </div>

              <div className="flex items-center justify-end gap-2 mt-4 pt-3 border-t border-slate-100 dark:border-slate-800">
                <Button size="sm" variant="outline">
                  Edit
                </Button>
                <Button size="sm" variant="ghost" className="text-rose-500 hover:text-rose-600">
                  Delete
                </Button>
              </div>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}
