import 'package:flutter/material.dart';

class UmmahAuthorModel {
  final String? id;
  final String name;
  final String? avatarUrl;
  final String? gender;

  const UmmahAuthorModel({
    this.id,
    required this.name,
    this.avatarUrl,
    this.gender,
  });

  factory UmmahAuthorModel.fromJson(Map<String, dynamic> json) {
    return UmmahAuthorModel(
      id: json['id'] as String?,
      name: json['name'] as String? ?? 'Community Member',
      avatarUrl: json['avatarUrl'] as String?,
      gender: json['gender'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarUrl': avatarUrl,
        'gender': gender,
      };
}

class UmmahPostModel {
  final String id;
  final String title;
  final String content;
  final String category;
  final bool isAnonymous;
  final UmmahAuthorModel author;
  int likesCount;
  int commentsCount;
  bool isLiked;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UmmahPostModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.isAnonymous = false,
    required this.author,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
    this.createdAt,
    this.updatedAt,
  });

  factory UmmahPostModel.fromJson(Map<String, dynamic> json) {
    return UmmahPostModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      category: json['category'] as String? ?? 'Halal Marriage',
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      author: json['author'] != null && json['author'] is Map<String, dynamic>
          ? UmmahAuthorModel.fromJson(json['author'] as Map<String, dynamic>)
          : const UmmahAuthorModel(name: 'Community Member'),
      likesCount: json['likesCount'] as int? ?? (json['likes'] as int? ?? 0),
      commentsCount: json['commentsCount'] as int? ?? (json['comments'] as int? ?? 0),
      isLiked: json['isLiked'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  IconData get icon {
    if (isAnonymous) return Icons.shield_rounded;
    switch (category) {
      case 'Wali Guidance':
      case 'Wali & Family':
        return Icons.supervisor_account_rounded;
      case 'Revert Support':
      case 'Reverts Support':
        return Icons.favorite_rounded;
      case 'Career & Family':
      case 'Career & Life':
        return Icons.work_outline_rounded;
      case 'Deen & Practice':
        return Icons.auto_stories_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  UmmahPostModel copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    bool? isAnonymous,
    UmmahAuthorModel? author,
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    DateTime? createdAt,
  }) {
    return UmmahPostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      author: author ?? this.author,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt,
    );
  }
}

class UmmahCommentModel {
  final String id;
  final String postId;
  final String content;
  final bool isAnonymous;
  final UmmahAuthorModel author;
  final DateTime? createdAt;

  const UmmahCommentModel({
    required this.id,
    required this.postId,
    required this.content,
    this.isAnonymous = false,
    required this.author,
    this.createdAt,
  });

  factory UmmahCommentModel.fromJson(Map<String, dynamic> json) {
    return UmmahCommentModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      postId: json['postId']?.toString() ?? '',
      content: json['content'] as String? ?? '',
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      author: json['author'] != null && json['author'] is Map<String, dynamic>
          ? UmmahAuthorModel.fromJson(json['author'] as Map<String, dynamic>)
          : const UmmahAuthorModel(name: 'Community Member'),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  String get timeAgo {
    if (createdAt == null) return 'recently';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inDays > 7) return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}

class UmmahResourceModel {
  final String id;
  final String title;
  final String slug;
  final String category;
  final String readTime;
  final String iconName;
  final String? thumbnailUrl;
  final String content;
  final String author;
  final DateTime? createdAt;

  const UmmahResourceModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.category,
    required this.readTime,
    required this.iconName,
    this.thumbnailUrl,
    required this.content,
    required this.author,
    this.createdAt,
  });

  factory UmmahResourceModel.fromJson(Map<String, dynamic> json) {
    return UmmahResourceModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      category: json['category'] as String? ?? 'Islamic Guidance',
      readTime: json['readTime'] as String? ?? '5 min read',
      iconName: json['iconName'] as String? ?? 'menu_book_rounded',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      content: json['content'] as String? ?? '',
      author: json['author'] as String? ?? 'HalalSwipe Editorial',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  IconData get icon {
    switch (iconName) {
      case 'menu_book_rounded':
        return Icons.menu_book_rounded;
      case 'auto_stories_rounded':
        return Icons.auto_stories_rounded;
      case 'verified_rounded':
        return Icons.verified_rounded;
      case 'family_restroom_rounded':
        return Icons.family_restroom_rounded;
      default:
        return Icons.article_rounded;
    }
  }
}
