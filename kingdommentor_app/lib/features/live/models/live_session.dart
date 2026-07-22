enum LiveSessionType { cohortClass, oneOnOneConsultation }
enum LiveSessionStatus { scheduled, live, ended, cancelled }

class LiveSession {
  final String id;
  final String? programId;
  final String? bookingId;
  final String hostMentorId;
  final LiveSessionType sessionType;
  final String title;
  final String roomName;
  final DateTime scheduledStartTime;
  final LiveSessionStatus status;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? fallbackMeetingUrl;
  final String? recordingR2Key;

  LiveSession({
    required this.id,
    this.programId,
    this.bookingId,
    required this.hostMentorId,
    required this.sessionType,
    required this.title,
    required this.roomName,
    required this.scheduledStartTime,
    required this.status,
    this.startedAt,
    this.endedAt,
    this.fallbackMeetingUrl,
    this.recordingR2Key,
  });

  factory LiveSession.fromJson(Map<String, dynamic> json) {
    return LiveSession(
      id: json['id'] as String,
      programId: json['program_id'] as String?,
      bookingId: json['booking_id'] as String?,
      hostMentorId: json['host_mentor_id'] as String,
      sessionType: json['session_type'] == 'one_on_one_consultation'
          ? LiveSessionType.oneOnOneConsultation
          : LiveSessionType.cohortClass,
      title: json['title'] as String? ?? '',
      roomName: json['room_name'] as String? ?? '',
      scheduledStartTime: DateTime.parse(json['scheduled_start_time'] as String? ?? DateTime.now().toIso8601String()),
      status: LiveSessionStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'scheduled'),
        orElse: () => LiveSessionStatus.scheduled,
      ),
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at'] as String) : null,
      endedAt: json['ended_at'] != null ? DateTime.parse(json['ended_at'] as String) : null,
      fallbackMeetingUrl: json['fallback_meeting_url'] as String?,
      recordingR2Key: json['recording_r2_key'] as String?,
    );
  }
}
