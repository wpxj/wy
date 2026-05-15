import 'package:supabase_flutter/supabase_flutter.dart';

/// 朋友圈动态模型
class Moment {
  final String id;
  final String userId;
  final String content;
  final List<String>? images;
  final int likeCount;
  final int commentCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Moment({
    required this.id,
    required this.userId,
    required this.content,
    this.images,
    this.likeCount = 0,
    this.commentCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Moment.fromJson(Map<String, dynamic> json) {
    return Moment(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      images: (json['images'] as List<dynamic>?)?.cast<String>(),
      likeCount: json['like_count'] as int? ?? 0,
      commentCount: json['comment_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'content': content,
      'images': images,
      'like_count': likeCount,
      'comment_count': commentCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Moment copyWith({
    String? id,
    String? userId,
    String? content,
    List<String>? images,
    int? likeCount,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Moment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      images: images ?? this.images,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// 朋友圈评论模型
class MomentComment {
  final String id;
  final String momentId;
  final String userId;
  final String content;
  final DateTime createdAt;

  MomentComment({
    required this.id,
    required this.momentId,
    required this.userId,
    required this.content,
    required this.createdAt,
  });

  factory MomentComment.fromJson(Map<String, dynamic> json) {
    return MomentComment(
      id: json['id'] as String,
      momentId: json['moment_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'moment_id': momentId,
      'user_id': userId,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// 朋友圈点赞模型
class MomentLike {
  final String id;
  final String momentId;
  final String userId;
  final DateTime createdAt;

  MomentLike({
    required this.id,
    required this.momentId,
    required this.userId,
    required this.createdAt,
  });

  factory MomentLike.fromJson(Map<String, dynamic> json) {
    return MomentLike(
      id: json['id'] as String,
      momentId: json['moment_id'] as String,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'moment_id': momentId,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
