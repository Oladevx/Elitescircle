import 'package:elites_circle_app/core/utils/safe_parse.dart';
class CommunityComment {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String body;
  final DateTime createdAt;

  CommunityComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.body,
    required this.createdAt,
  });

  factory CommunityComment.fromJson(Map<String, dynamic> json) {
    return CommunityComment(
      id: json['id'] as String,
      postId: (json['post_id'] ?? json['postId'] ?? '') as String,
      authorId: (json['author_id'] ?? json['authorId'] ?? '') as String,
      authorName: (json['author_name'] ?? json['authorName'] ?? 'Community Member') as String,
      authorAvatar: (json['author_avatar'] ?? json['authorAvatar']) as String?,
      body: json['body'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? safeParseDateTime(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar': authorAvatar,
      'body': body,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
