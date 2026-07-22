enum EnrollmentStatus { active, completed, dropped, refunded }

class ProgramEnrollment {
  final String id;
  final String programId;
  final String studentId;
  final EnrollmentStatus status;
  final DateTime enrolledAt;
  final double enrolledPrice;
  final DateTime? completedAt;
  final String? studentName;

  ProgramEnrollment({
    required this.id,
    required this.programId,
    required this.studentId,
    required this.status,
    required this.enrolledAt,
    required this.enrolledPrice,
    this.completedAt,
    this.studentName,
  });

  factory ProgramEnrollment.fromJson(Map<String, dynamic> json) {
    return ProgramEnrollment(
      id: json['id'] as String,
      programId: json['program_id'] as String,
      studentId: json['student_id'] as String,
      status: EnrollmentStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'active'),
        orElse: () => EnrollmentStatus.active,
      ),
      enrolledAt: DateTime.parse(json['enrolled_at'] as String? ?? DateTime.now().toIso8601String()),
      enrolledPrice: (json['enrolled_price'] as num?)?.toDouble() ?? 0.0,
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : null,
      studentName: json['profiles'] != null ? json['profiles']['full_name'] as String? : null,
    );
  }
}
