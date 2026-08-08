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
  });

  factory ConsultationBooking.fromJson(Map<String, dynamic> json) {
    return ConsultationBooking(
      id: json['id'] as String,
      slotId: (json['slot_id'] ?? json['slotId'] ?? '') as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      mentorName: (json['mentor_name'] ?? json['mentorName'] ?? 'Dr. Sarah Vance') as String,
      studentId: (json['student_id'] ?? json['studentId'] ?? '') as String,
      startTime: json['start_time'] != null ? DateTime.parse(json['start_time'] as String) : DateTime.now(),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time'] as String) : DateTime.now().add(const Duration(hours: 1)),
      status: json['status'] as String? ?? 'confirmed',
      cancellationWindowHours: (json['cancellation_window_hours'] ?? json['cancellationWindowHours'] ?? 24) as int,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      cancelledAt: json['cancelled_at'] != null ? DateTime.parse(json['cancelled_at'] as String) : null,
      isLateCancellation: (json['is_late_cancellation'] ?? json['isLateCancellation'] ?? false) as bool,
    );
  }

  bool get isEligibleForFreeCancellation {
    final now = DateTime.now();
    return startTime.difference(now).inHours >= cancellationWindowHours;
  }
}
