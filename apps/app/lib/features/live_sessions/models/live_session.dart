class LiveSession {
  final String id;
  final String? mentorshipId;
  final String? bookingId;
  final String hostId;
  final String title;
  final String roomName;
  final String serverUrl;
  final String status; // 'scheduled', 'live', 'ended'
  final DateTime scheduledAt;
  final String? overrideUrl;
  final DateTime createdAt;

  LiveSession({
    required this.id,
    this.mentorshipId,
    this.bookingId,
    required this.hostId,
    required this.title,
    required this.roomName,
    this.serverUrl = 'https://meet.jit.si',
    required this.status,
    required this.scheduledAt,
    this.overrideUrl,
    required this.createdAt,
  });

  factory LiveSession.fromJson(Map<String, dynamic> json) {
    return LiveSession(
      id: json['id'] as String,
      mentorshipId: (json['mentorship_id'] ?? json['mentorshipId']) as String?,
      bookingId: (json['booking_id'] ?? json['bookingId']) as String?,
      hostId: (json['host_id'] ?? json['hostId'] ?? '') as String,
      title: json['title'] as String? ?? 'Cohort Live Session',
      roomName: (json['room_name'] ?? json['roomName'] ?? '') as String,
      serverUrl: (json['server_url'] ?? json['serverUrl'] ?? 'https://meet.jit.si') as String,
      status: json['status'] as String? ?? 'scheduled',
      scheduledAt: json['scheduled_at'] != null ? DateTime.parse(json['scheduled_at'] as String) : DateTime.now(),
      overrideUrl: (json['override_url'] ?? json['overrideUrl']) as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }

  bool get isLive => status == 'live';
  bool get hasEmergencyOverride => overrideUrl != null && overrideUrl!.isNotEmpty;
}
