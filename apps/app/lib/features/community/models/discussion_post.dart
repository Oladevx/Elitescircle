import 'package:elites_circle_app/core/utils/safe_parse.dart';
class DiscussionPost {
  final String id;
  final String mentorshipId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String type; // 'discussion', 'testimony', 'announcement'
  final String body;
  final int commentCount;
  final DateTime createdAt;
  final DateTime? deletedAt;

  DiscussionPost({
    required this.id,
    required this.mentorshipId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.type,
    required this.body,
    this.commentCount = 0,
    required this.createdAt,
    this.deletedAt,
  });

  factory DiscussionPost.fromJson(Map<String, dynamic> json) {
    return DiscussionPost(
      id: json['id'] as String,
      mentorshipId: (json['mentorship_id'] ?? json['mentorshipId'] ?? '') as String,
      authorId: (json['author_id'] ?? json['authorId'] ?? '') as String,
      authorName: (json['author_name'] ?? json['authorName'] ?? 'Community Member') as String,
      authorAvatar: (json['author_avatar'] ?? json['authorAvatar']) as String?,
      type: json['type'] as String? ?? 'discussion',
      body: json['body'] as String? ?? '',
      commentCount: (json['comment_count'] ?? json['commentCount'] ?? 0) as int,
      createdAt: json['created_at'] != null
          ? safeParseDateTime(json['created_at'])
          : DateTime.now(),
      deletedAt: json['deleted_at'] != null
          ? safeParseDateTime(json['deleted_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mentorship_id': mentorshipId,
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar': authorAvatar,
      'type': type,
      'body': body,
      'comment_count': commentCount,
      'created_at': createdAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }

  bool get isAnnouncement => type == 'announcement';
  bool get isTestimony => type == 'testimony';
}
