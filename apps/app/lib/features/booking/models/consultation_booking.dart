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
      slotId: json['slot_id'] ?? json['slotId'] ?? '',
      mentorId: json['mentor_id'] ?? json['mentorId'] ?? '',
      mentorName: json['mentor_name'] ?? json['mentorName'] ?? 'Dr. Sarah Vance',
      studentId: json['student_id'] ?? json['studentId'] ?? '',
      startTime: json['start_time'] != null ? DateTime.parse(json['start_time']) : DateTime.now(),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : DateTime.now().add(const Duration(hours: 1)),
      status: json['status'] as String? ?? 'confirmed',
      cancellationWindowHours: json['cancellation_window_hours'] ?? json['cancellationWindowHours'] ?? 24,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      cancelledAt: json['cancelled_at'] != null ? DateTime.parse(json['cancelled_at']) : null,
      isLateCancellation: json['is_late_cancellation'] ?? json['isLateCancellation'] ?? false,
    );
  }

  bool get isEligibleForFreeCancellation {
    final now = DateTime.now();
    return startTime.difference(now).inHours >= cancellationWindowHours;
  }
}
