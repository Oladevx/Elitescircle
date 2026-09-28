import 'package:elites_circle_app/core/utils/safe_parse.dart';
class PrayerRequest {
  final String id;
  final String? authorId; // NULL when isAnonymous is true
  final String authorName; // 'Anonymous Believer' when isAnonymous is true
  final String? authorAvatar;
  final bool isAnonymous;
  final String title;
  final String body;
  final String status;
  final int responseCount;
  final DateTime createdAt;

  PrayerRequest({
    required this.id,
    this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.isAnonymous,
    required this.title,
    required this.body,
    required this.status,
    this.responseCount = 0,
    required this.createdAt,
  });

  factory PrayerRequest.fromJson(Map<String, dynamic> json) {
    return PrayerRequest(
      id: json['id'] as String,
      authorId: (json['author_id'] ?? json['authorId']) as String?,
      authorName: (json['author_name'] ?? json['authorName'] ?? 'Anonymous Believer') as String,
      authorAvatar: (json['author_avatar'] ?? json['authorAvatar']) as String?,
      isAnonymous: (json['is_anonymous'] ?? json['isAnonymous'] ?? false) as bool,
      title: json['title'] as String? ?? 'Prayer Intent',
      body: json['body'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      responseCount: (json['response_count'] ?? json['responseCount'] ?? 0) as int,
      createdAt: json['created_at'] != null
          ? safeParseDateTime(json['created_at'])
          : DateTime.now(),
    );
  }
}
