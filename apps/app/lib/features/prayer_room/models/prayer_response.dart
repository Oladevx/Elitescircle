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
      requestId: json['request_id'] ?? json['requestId'] ?? '',
      mentorId: json['mentor_id'] ?? json['mentorId'] ?? '',
      mentorName: json['mentor_name'] ?? json['mentorName'] ?? 'Executive Mentor',
      mentorAvatar: json['mentor_avatar'] ?? json['mentorAvatar'],
      body: json['body'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
