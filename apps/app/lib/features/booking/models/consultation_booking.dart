import 'package:elites_circle_app/core/utils/safe_parse.dart';
class ConsultationBooking {
  final String id;
  final String slotId;
  final String mentorId;
  final String mentorName;
  final String studentId;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // 'confirmed', 'cancelled', 'completed'
  final int cancellationWindowHours;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final bool isLateCancellation;
  final String? meetingUrl;

  ConsultationBooking({
    required this.id,
    required this.slotId,
    required this.mentorId,
    required this.mentorName,
    required this.studentId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.cancellationWindowHours = 24,
    required this.createdAt,
    this.cancelledAt,
    this.isLateCancellation = false,
    this.meetingUrl,
  });

  factory ConsultationBooking.fromJson(Map<String, dynamic> json) {
    return ConsultationBooking(
      id: json['id'] as String,
      slotId: (json['slot_id'] ?? json['slotId'] ?? '') as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      mentorName: (json['mentor_name'] ?? json['mentorName'] ?? '') as String,
      studentId: (json['student_id'] ?? json['studentId'] ?? '') as String,
      startTime: json['start_time'] != null ? safeParseDateTime(json['start_time']) : DateTime.now(),
      endTime: json['end_time'] != null ? safeParseDateTime(json['end_time']) : DateTime.now().add(const Duration(hours: 1)),
      status: json['status'] as String? ?? 'confirmed',
      cancellationWindowHours: (json['cancellation_window_hours'] ?? json['cancellationWindowHours'] ?? 24) as int,
      createdAt: json['created_at'] != null ? safeParseDateTime(json['created_at']) : DateTime.now(),
      cancelledAt: json['cancelled_at'] != null ? safeParseDateTime(json['cancelled_at']) : null,
      isLateCancellation: (json['is_late_cancellation'] ?? json['isLateCancellation'] ?? false) as bool,
      meetingUrl: (json['meeting_url'] ?? json['meetingUrl'] ?? json['join_url'] ?? json['joinUrl']) as String?,
    );
  }

  bool get isEligibleForFreeCancellation {
    final now = DateTime.now();
    return startTime.difference(now).inHours >= cancellationWindowHours;
  }
}
