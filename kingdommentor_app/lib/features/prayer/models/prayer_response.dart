class PrayerResponse {
  final String id;
  final String requestId;
  final String mentorId;
  final String? scriptureReference;
  final String prayerContent;
  final bool isPrivateToRequester;
  final DateTime createdAt;

  PrayerResponse({
    required this.id,
    required this.requestId,
    required this.mentorId,
    this.scriptureReference,
    required this.prayerContent,
    required this.isPrivateToRequester,
    required this.createdAt,
  });

  factory PrayerResponse.fromJson(Map<String, dynamic> json) {
    return PrayerResponse(
      id: json['id'] as String,
      requestId: json['request_id'] as String,
      mentorId: json['mentor_id'] as String,
      scriptureReference: json['scripture_reference'] as String?,
      prayerContent: json['prayer_content'] as String? ?? '',
      isPrivateToRequester: json['is_private_to_requester'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
