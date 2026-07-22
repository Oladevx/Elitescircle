enum BookingStatus { held, confirmed, cancelled, rescheduled, completed }

class ConsultationBooking {
  final String id;
  final String mentorId;
  final String studentId;
  final DateTime startTime;
  final DateTime endTime;
  final BookingStatus status;
  final DateTime? holdExpiresAt;
  final double feeAmount;
  final String? meetingLink;
  final String? studentNotes;
  final String? studentName;
  final String? mentorName;

  ConsultationBooking({
    required this.id,
    required this.mentorId,
    required this.studentId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.holdExpiresAt,
    required this.feeAmount,
    this.meetingLink,
    this.studentNotes,
    this.studentName,
    this.mentorName,
  });

  factory ConsultationBooking.fromJson(Map<String, dynamic> json) {
    return ConsultationBooking(
      id: json['id'] as String,
      mentorId: json['mentor_id'] as String,
      studentId: json['student_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'held'),
        orElse: () => BookingStatus.held,
      ),
      holdExpiresAt: json['hold_expires_at'] != null ? DateTime.parse(json['hold_expires_at'] as String) : null,
      feeAmount: (json['fee_amount'] as num?)?.toDouble() ?? 0.0,
      meetingLink: json['meeting_link'] as String?,
      studentNotes: json['student_notes'] as String?,
      studentName: json['student_profile'] != null ? json['student_profile']['full_name'] as String? : null,
      mentorName: json['mentor_profile'] != null ? json['mentor_profile']['full_name'] as String? : null,
    );
  }
}
