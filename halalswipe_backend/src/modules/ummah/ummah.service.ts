import { UmmahPost, UmmahComment, UmmahLike, UmmahResource, Profile, User } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { UnauthorizedError } from '../../common/errors/unauthorized.error';

export interface CreatePostDto {
  title: string;
  content: string;
  category?: string;
  isAnonymous?: boolean;
}

export interface CreateCommentDto {
  content: string;
  isAnonymous?: boolean;
}

export class UmmahService {
  /**
   * Fetch all active posts with category filtering, pagination, and calculated isLiked status
   */
  async getPosts(currentUserId: string, page = 1, limit = 20, category?: string, sort = 'latest') {
    const skip = (page - 1) * limit;
    const filter: Record<string, any> = { status: 'ACTIVE' };
    
    if (category && category !== 'All' && category !== 'ALL') {
      filter.category = category;
    }

    const sortOptions: Record<string, 1 | -1> = 
      sort === 'trending' ? { likesCount: -1, commentsCount: -1, createdAt: -1 } : { createdAt: -1 };

    const [rawPosts, total] = await Promise.all([
      UmmahPost.find(filter)
        .sort(sortOptions)
        .skip(skip)
        .limit(limit)
        .lean(),
      UmmahPost.countDocuments(filter),
    ]);

    if (rawPosts.length === 0) {
      return {
        posts: [],
        meta: {
          page,
          limit,
          total,
          totalPages: 0,
          hasNextPage: false,
        },
      };
    }

    const postIds = rawPosts.map((p) => p._id);
    const nonAnonUserIds = rawPosts
      .filter((p) => !p.isAnonymous)
      .map((p) => p.userId);

    // Fetch user profiles & current user's likes in parallel
    const [profiles, userLikes] = await Promise.all([
      Profile.find({ userId: { $in: nonAnonUserIds } }).lean(),
      UmmahLike.find({ postId: { $in: postIds }, userId: currentUserId }).lean(),
    ]);

    const profileMap = new Map(profiles.map((p) => [p.userId.toString(), p]));
    const likedPostSet = new Set(userLikes.map((l) => l.postId.toString()));

    const posts = rawPosts.map((post) => {
      const isAnon = Boolean(post.isAnonymous);
      const postProfile = isAnon ? null : profileMap.get(post.userId.toString());

      return {
        id: post._id.toString(),
        title: post.title,
        content: post.content,
        category: post.category || 'Halal Marriage',
        isAnonymous: isAnon,
        author: {
          id: isAnon ? null : post.userId.toString(),
          name: isAnon ? 'Anonymous Member' : (postProfile?.fullName || 'Community Member'),
          avatarUrl: isAnon ? null : (postProfile?.photos?.[0] || null),
          gender: isAnon ? null : postProfile?.gender,
        },
        likesCount: post.likesCount || 0,
        commentsCount: post.commentsCount || 0,
        isLiked: likedPostSet.has(post._id.toString()),
        createdAt: post.createdAt,
        updatedAt: post.updatedAt,
      };
    });

    return {
      posts,
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
        hasNextPage: page * limit < total,
      },
    };
  }

  /**
   * Get single post detail by ID
   */
  async getPostById(currentUserId: string, postId: string) {
    const post = await UmmahPost.findById(postId).lean();
    if (!post || post.status === 'DELETED') {
      throw new NotFoundError('Discussion post not found');
    }

    const [profile, isLiked] = await Promise.all([
      post.isAnonymous ? null : Profile.findOne({ userId: post.userId }).lean(),
      UmmahLike.exists({ postId: post._id, userId: currentUserId }),
    ]);

    const isAnon = Boolean(post.isAnonymous);

    return {
      id: post._id.toString(),
      title: post.title,
      content: post.content,
      category: post.category || 'Halal Marriage',
      isAnonymous: isAnon,
      author: {
        id: isAnon ? null : post.userId.toString(),
        name: isAnon ? 'Anonymous Member' : (profile?.fullName || 'Community Member'),
        avatarUrl: isAnon ? null : (profile?.photos?.[0] || null),
      },
      likesCount: post.likesCount || 0,
      commentsCount: post.commentsCount || 0,
      isLiked: Boolean(isLiked),
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
    };
  }

  /**
   * Create a new post
   */
  async createPost(userId: string, data: CreatePostDto) {
    const isAnon = Boolean(data.isAnonymous);

    const post = await UmmahPost.create({
      userId,
      title: data.title.trim(),
      content: data.content.trim(),
      category: data.category || 'Halal Marriage',
      isAnonymous: isAnon,
      likesCount: 0,
      commentsCount: 0,
      status: 'ACTIVE',
    });

    const profile = isAnon ? null : await Profile.findOne({ userId }).lean();

    return {
      id: post._id.toString(),
      title: post.title,
      content: post.content,
      category: post.category,
      isAnonymous: isAnon,
      author: {
        id: isAnon ? null : userId,
        name: isAnon ? 'Anonymous Member' : (profile?.fullName || 'You'),
        avatarUrl: isAnon ? null : (profile?.photos?.[0] || null),
      },
      likesCount: 0,
      commentsCount: 0,
      isLiked: false,
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
    };
  }

  /**
   * Delete post (only author or admin)
   */
  async deletePost(userId: string, postId: string) {
    const post = await UmmahPost.findById(postId);
    if (!post) throw new NotFoundError('Post not found');
    if (post.userId.toString() !== userId) {
      throw new UnauthorizedError('You are not authorized to delete this post');
    }

    await UmmahPost.findByIdAndUpdate(postId, { status: 'DELETED' });
    return { deleted: true };
  }

  /**
   * Toggle Like on a post (Atomic)
   */
  async toggleLike(userId: string, postId: string) {
    const post = await UmmahPost.findById(postId);
    if (!post || post.status === 'DELETED') {
      throw new NotFoundError('Post not found');
    }

    const existingLike = await UmmahLike.findOne({ postId, userId });

    if (existingLike) {
      await Promise.all([
        UmmahLike.findByIdAndDelete(existingLike._id),
        UmmahPost.findByIdAndUpdate(postId, { $inc: { likesCount: -1 } }),
      ]);
      const updated = await UmmahPost.findById(postId).select('likesCount');
      return { 
        postId, 
        liked: false, 
        isLiked: false, 
        likesCount: Math.max(0, updated?.likesCount || 0) 
      };
    }

    await Promise.all([
      UmmahLike.create({ postId, userId }),
      UmmahPost.findByIdAndUpdate(postId, { $inc: { likesCount: 1 } }),
    ]);
    const updated = await UmmahPost.findById(postId).select('likesCount');
    return { 
      postId, 
      liked: true, 
      isLiked: true, 
      likesCount: updated?.likesCount || 1 
    };
  }

  /**
   * Get comments for a post with author profile and pagination
   */
  async getComments(postId: string, page = 1, limit = 50) {
    const skip = (page - 1) * limit;
    const filter = { postId, status: 'ACTIVE' };

    const [rawComments, total] = await Promise.all([
      UmmahComment.find(filter)
        .sort({ createdAt: 1 })
        .skip(skip)
        .limit(limit)
        .lean(),
      UmmahComment.countDocuments(filter),
    ]);

    const nonAnonUserIds = rawComments
      .filter((c) => !c.isAnonymous)
      .map((c) => c.userId);

    const profiles = await Profile.find({ userId: { $in: nonAnonUserIds } }).lean();
    const profileMap = new Map(profiles.map((p) => [p.userId.toString(), p]));

    const comments = rawComments.map((comment) => {
      const isAnon = Boolean(comment.isAnonymous);
      const profile = isAnon ? null : profileMap.get(comment.userId.toString());

      return {
        id: comment._id.toString(),
        postId: comment.postId.toString(),
        content: comment.content,
        isAnonymous: isAnon,
        author: {
          id: isAnon ? null : comment.userId.toString(),
          name: isAnon ? 'Anonymous Member' : (profile?.fullName || 'Community Member'),
          avatarUrl: isAnon ? null : (profile?.photos?.[0] || null),
        },
        createdAt: comment.createdAt,
      };
    });

    return {
      comments,
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  /**
   * Add a comment to a post
   */
  async addComment(userId: string, postId: string, data: CreateCommentDto) {
    const post = await UmmahPost.findById(postId);
    if (!post || post.status === 'DELETED') {
      throw new NotFoundError('Post not found');
    }

    const isAnon = Boolean(data.isAnonymous);

    const [comment] = await Promise.all([
      UmmahComment.create({
        userId,
        postId,
        content: data.content.trim(),
        isAnonymous: isAnon,
        status: 'ACTIVE',
      }),
      UmmahPost.findByIdAndUpdate(postId, { $inc: { commentsCount: 1 } }),
    ]);

    const profile = isAnon ? null : await Profile.findOne({ userId }).lean();

    return {
      id: comment._id.toString(),
      postId: comment.postId.toString(),
      content: comment.content,
      isAnonymous: isAnon,
      author: {
        id: isAnon ? null : userId,
        name: isAnon ? 'Anonymous Member' : (profile?.fullName || 'You'),
        avatarUrl: isAnon ? null : (profile?.photos?.[0] || null),
      },
      createdAt: comment.createdAt,
    };
  }

  /**
   * Delete comment (only author or post owner)
   */
  async deleteComment(userId: string, commentId: string) {
    const comment = await UmmahComment.findById(commentId);
    if (!comment) throw new NotFoundError('Comment not found');

    if (comment.userId.toString() !== userId) {
      throw new UnauthorizedError('You are not authorized to delete this comment');
    }

    await Promise.all([
      UmmahComment.findByIdAndUpdate(commentId, { status: 'DELETED' }),
      UmmahPost.findByIdAndUpdate(comment.postId, { $inc: { commentsCount: -1 } }),
    ]);

    return { deleted: true };
  }

  /**
   * Get all published resources/guides
   */
  async getResources(category?: string) {
    const filter: Record<string, any> = { isPublished: true };
    if (category && category !== 'All') {
      filter.category = category;
    }

    const resources = await UmmahResource.find(filter)
      .sort({ orderIndex: 1, createdAt: -1 })
      .lean();

    return resources.map((r) => ({
      id: r._id.toString(),
      title: r.title,
      slug: r.slug,
      category: r.category,
      readTime: r.readTime,
      iconName: r.iconName,
      thumbnailUrl: r.thumbnailUrl || null,
      author: r.author,
      content: r.content,
      createdAt: r.createdAt,
    }));
  }

  /**
   * Get single resource detail by ID or Slug
   */
  async getResourceDetail(idOrSlug: string) {
    let resource = await UmmahResource.findOne({
      $or: [{ _id: idOrSlug.match(/^[0-9a-fA-F]{24}$/) ? idOrSlug : null }, { slug: idOrSlug }],
      isPublished: true,
    }).lean();

    if (!resource) {
      throw new NotFoundError('Resource article not found');
    }

    return {
      id: resource._id.toString(),
      title: resource.title,
      slug: resource.slug,
      category: resource.category,
      readTime: resource.readTime,
      iconName: resource.iconName,
      thumbnailUrl: resource.thumbnailUrl || null,
      content: resource.content,
      author: resource.author,
      createdAt: resource.createdAt,
    };
  }
}
