import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../models/ummah_models.dart';

class UmmahController extends ChangeNotifier {
  final NetworkCaller _networkCaller;

  int _selectedTabIndex = 0; // 0: Discussions, 1: Resources
  String _selectedCategory = 'All';

  bool _isLoadingPosts = false;
  bool _isLoadingResources = false;
  bool _isPosting = false;
  bool _isLoadingComments = false;
  String? _postsError;
  String? _resourcesError;

  List<UmmahPostModel> _posts = [];
  List<UmmahResourceModel> _resources = [];
  List<UmmahCommentModel> _currentComments = [];
  String? _activePostIdForComments;

  int get selectedTabIndex => _selectedTabIndex;
  String get selectedCategory => _selectedCategory;
  bool get isLoadingPosts => _isLoadingPosts;
  bool get isLoadingResources => _isLoadingResources;
  bool get isPosting => _isPosting;
  bool get isLoadingComments => _isLoadingComments;
  String? get postsError => _postsError;
  String? get resourcesError => _resourcesError;

  List<UmmahPostModel> get posts => List.unmodifiable(_posts);
  List<UmmahResourceModel> get resources => List.unmodifiable(_resources);
  List<UmmahCommentModel> get currentComments => List.unmodifiable(_currentComments);
  String? get activePostIdForComments => _activePostIdForComments;

  static const List<String> categories = [
    'All',
    'Halal Marriage',
    'Deen & Practice',
    'Career & Life',
    'Reverts Support',
    'Wali & Family',
  ];

  bool _isDisposed = false;
  bool get isDisposed => _isDisposed;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  UmmahController({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller() {
    init();
  }

  void init() {
    fetchPosts();
    fetchResources();
  }

  void setSelectedTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
    fetchPosts(category: category == 'All' ? null : category);
  }

  /// Fetch discussion posts from backend
  Future<void> fetchPosts({bool refresh = false, String? category}) async {
    if (_isLoadingPosts && !refresh) return;

    _isLoadingPosts = true;
    _postsError = null;
    notifyListeners();

    try {
      final effectiveCategory = category ?? (_selectedCategory == 'All' ? null : _selectedCategory);
      final queryParams = <String, dynamic>{
        'page': 1,
        'limit': 30,
      };
      if (effectiveCategory != null && effectiveCategory.isNotEmpty) {
        queryParams['category'] = effectiveCategory;
      }

      final response = await _networkCaller.getRequest<List<UmmahPostModel>>(
        endpoint: ApiEndpoints.ummahPosts,
        queryParams: queryParams,
        fromJson: (json) {
          if (json is List) {
            return json.map((e) => UmmahPostModel.fromJson(e as Map<String, dynamic>)).toList();
          } else if (json is Map<String, dynamic> && json['posts'] is List) {
            return (json['posts'] as List)
                .map((e) => UmmahPostModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
          return [];
        },
      );

      if (_isDisposed) return;

      if (response.isSuccess && response.data != null) {
        _posts = response.data!;
      } else {
        _postsError = response.message ?? 'Failed to load Ummah discussions';
      }
    } catch (e, stack) {
      if (_isDisposed) return;
      developer.log('Error fetching Ummah posts: $e', stackTrace: stack);
      _postsError = 'Network error. Please pull down to refresh.';
    } finally {
      if (!_isDisposed) {
        _isLoadingPosts = false;
        notifyListeners();
      }
    }
  }

  /// Fetch published educational and fiqh resources
  Future<void> fetchResources({bool refresh = false}) async {
    if (_isLoadingResources && !refresh) return;

    _isLoadingResources = true;
    _resourcesError = null;
    notifyListeners();

    try {
      final response = await _networkCaller.getRequest<List<UmmahResourceModel>>(
        endpoint: ApiEndpoints.ummahResources,
        fromJson: (json) {
          if (json is List) {
            return json.map((e) => UmmahResourceModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return [];
        },
      );

      if (_isDisposed) return;

      if (response.isSuccess && response.data != null) {
        _resources = response.data!;
      } else {
        _resourcesError = response.message ?? 'Failed to load Islamic resources';
      }
    } catch (e, stack) {
      if (_isDisposed) return;
      developer.log('Error fetching resources: $e', stackTrace: stack);
      _resourcesError = 'Could not load resources.';
    } finally {
      if (!_isDisposed) {
        _isLoadingResources = false;
        notifyListeners();
      }
    }
  }

  /// Publish a new post
  Future<bool> createPost({
    required String title,
    required String content,
    required String category,
    bool isAnonymous = false,
  }) async {
    _isPosting = true;
    notifyListeners();

    try {
      final response = await _networkCaller.postRequest<UmmahPostModel>(
        endpoint: ApiEndpoints.ummahPosts,
        body: {
          'title': title.trim(),
          'content': content.trim(),
          'category': category,
          'isAnonymous': isAnonymous,
        },
        fromJson: (json) => UmmahPostModel.fromJson(json as Map<String, dynamic>),
      );

      if (response.isSuccess && response.data != null) {
        _posts.insert(0, response.data!);
        _selectedTabIndex = 0;
        _isPosting = false;
        notifyListeners();
        return true;
      }
    } catch (e, stack) {
      developer.log('Error creating Ummah post: $e', stackTrace: stack);
    }

    _isPosting = false;
    notifyListeners();
    return false;
  }

  /// Toggle Like with optimistic UI update
  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final currentPost = _posts[index];
    final originalIsLiked = currentPost.isLiked;
    final originalLikesCount = currentPost.likesCount;

    // Optimistic Update
    final newIsLiked = !originalIsLiked;
    final newLikesCount = newIsLiked ? originalLikesCount + 1 : (originalLikesCount > 0 ? originalLikesCount - 1 : 0);

    _posts[index] = currentPost.copyWith(
      isLiked: newIsLiked,
      likesCount: newLikesCount,
    );
    notifyListeners();

    try {
      final response = await _networkCaller.postRequest(
        endpoint: '${ApiEndpoints.ummahPosts}/$postId/like',
      );

      if (!response.isSuccess) {
        // Rollback on failure
        _posts[index] = currentPost.copyWith(
          isLiked: originalIsLiked,
          likesCount: originalLikesCount,
        );
        notifyListeners();
      }
    } catch (e) {
      // Rollback on network exception
      _posts[index] = currentPost.copyWith(
        isLiked: originalIsLiked,
        likesCount: originalLikesCount,
      );
      notifyListeners();
    }
  }

  /// Fetch comments for a specific post
  Future<void> fetchComments(String postId) async {
    _activePostIdForComments = postId;
    _isLoadingComments = true;
    _currentComments = [];
    notifyListeners();

    try {
      final response = await _networkCaller.getRequest<List<UmmahCommentModel>>(
        endpoint: '${ApiEndpoints.ummahPosts}/$postId/comments',
        fromJson: (json) {
          if (json is List) {
            return json.map((e) => UmmahCommentModel.fromJson(e as Map<String, dynamic>)).toList();
          } else if (json is Map<String, dynamic> && json['comments'] is List) {
            return (json['comments'] as List)
                .map((e) => UmmahCommentModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
          return [];
        },
      );

      if (response.isSuccess && response.data != null) {
        _currentComments = response.data!;
      }
    } catch (e, stack) {
      developer.log('Error fetching comments for post $postId: $e', stackTrace: stack);
    } finally {
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// Add comment to post
  Future<bool> addComment({
    required String postId,
    required String content,
    bool isAnonymous = false,
  }) async {
    try {
      final response = await _networkCaller.postRequest<UmmahCommentModel>(
        endpoint: '${ApiEndpoints.ummahPosts}/$postId/comments',
        body: {
          'content': content.trim(),
          'isAnonymous': isAnonymous,
        },
        fromJson: (json) => UmmahCommentModel.fromJson(json as Map<String, dynamic>),
      );

      if (response.isSuccess && response.data != null) {
        _currentComments.add(response.data!);
        // Update post comment count locally
        final postIndex = _posts.indexWhere((p) => p.id == postId);
        if (postIndex != -1) {
          _posts[postIndex] = _posts[postIndex].copyWith(
            commentsCount: _posts[postIndex].commentsCount + 1,
          );
        }
        notifyListeners();
        return true;
      }
    } catch (e, stack) {
      developer.log('Error adding comment: $e', stackTrace: stack);
    }
    return false;
  }

  /// Delete a post
  Future<bool> deletePost(String postId) async {
    try {
      final response = await _networkCaller.deleteRequest(
        endpoint: '${ApiEndpoints.ummahPosts}/$postId',
      );
      if (response.isSuccess) {
        _posts.removeWhere((p) => p.id == postId);
        notifyListeners();
        return true;
      }
    } catch (e, stack) {
      developer.log('Error deleting post $postId: $e', stackTrace: stack);
    }
    return false;
  }

  /// Delete a comment
  Future<bool> deleteComment(String postId, String commentId) async {
    try {
      final response = await _networkCaller.deleteRequest(
        endpoint: '/ummah/comments/$commentId',
      );
      if (response.isSuccess) {
        _currentComments.removeWhere((c) => c.id == commentId);
        final postIndex = _posts.indexWhere((p) => p.id == postId);
        if (postIndex != -1 && _posts[postIndex].commentsCount > 0) {
          _posts[postIndex] = _posts[postIndex].copyWith(
            commentsCount: _posts[postIndex].commentsCount - 1,
          );
        }
        notifyListeners();
        return true;
      }
    } catch (e, stack) {
      developer.log('Error deleting comment $commentId: $e', stackTrace: stack);
    }
    return false;
  }

  /// Report a post or user content for moderation
  Future<bool> reportPost({
    required String postId,
    required String reportedUserId,
    required String reason,
    String? description,
    String? commentId,
  }) async {
    try {
      final body = <String, dynamic>{
        'reason': reason,
        'description': description ?? (commentId != null ? 'Reported from Ummah Comment' : 'Reported from Ummah Discussion Post'),
        'targetType': commentId != null ? 'COMMENT' : (postId.isNotEmpty ? 'POST' : 'USER'),
      };

      if (reportedUserId.isNotEmpty) {
        body['reportedId'] = reportedUserId;
      }
      if (postId.isNotEmpty) {
        body['targetPostId'] = postId;
      }
      if (commentId != null && commentId.isNotEmpty) {
        body['targetCommentId'] = commentId;
      }

      final response = await _networkCaller.postRequest(
        endpoint: ApiEndpoints.safetyReport,
        body: body,
      );
      return response.isSuccess;
    } catch (e, stack) {
      developer.log('Error reporting post $postId: $e', stackTrace: stack);
      return false;
    }
  }

  /// Block a user and hide their posts from feed
  Future<bool> blockUser(String blockedUserId) async {
    try {
      final response = await _networkCaller.postRequest(
        endpoint: ApiEndpoints.safetyBlock,
        body: {'blockedId': blockedUserId},
      );
      if (response.isSuccess) {
        // Immediately remove all posts by this author from local feed
        _posts.removeWhere((p) => p.author.id == blockedUserId);
        notifyListeners();
        return true;
      }
    } catch (e, stack) {
      developer.log('Error blocking user $blockedUserId: $e', stackTrace: stack);
    }
    return false;
  }
}
