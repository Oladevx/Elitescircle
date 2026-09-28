import 'package:elites_circle_app/core/utils/safe_parse.dart';
class PrayerResponse {
  final String id;
  final String requestId;
  final String mentorId;
  final String mentorName;
  final String? mentorAvatar;
  final String body;
  final DateTime createdAt;

  PrayerResponse({
    required this.id,
    required this.requestId,
    required this.mentorId,
    required this.mentorName,
    this.mentorAvatar,
    required this.body,
    required this.createdAt,
  });

  factory PrayerResponse.fromJson(Map<String, dynamic> json) {
    return PrayerResponse(
      id: json['id'] as String,
      requestId: (json['request_id'] ?? json['requestId'] ?? '') as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      mentorName: (json['mentor_name'] ?? json['mentorName'] ?? 'Mentor') as String,
      mentorAvatar: (json['mentor_avatar'] ?? json['mentorAvatar']) as String?,
      body: json['body'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? safeParseDateTime(json['created_at'])
          : DateTime.now(),
    );
  }
}
