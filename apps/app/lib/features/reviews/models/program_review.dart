class ProgramReview {
  final String id;
  final String programId;
  final String studentId;
  final String mentorId;
  final String studentName;
  final int rating; // 1-5
  final String comment;
  final DateTime createdAt;

  ProgramReview({
    required this.id,
    required this.programId,
    required this.studentId,
    required this.mentorId,
    required this.studentName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ProgramReview.fromJson(Map<String, dynamic> json) {
    return ProgramReview(
      id: json['id'] as String,
      programId: json['program_id'] ?? json['programId'] ?? '',
      studentId: json['student_id'] ?? json['studentId'] ?? '',
      mentorId: json['mentor_id'] ?? json['mentorId'] ?? '',
      studentName: json['student_name'] ?? json['studentName'] ?? 'Enrolled Student',
      rating: json['rating'] as int? ?? 5,
      comment: json['comment'] as String? ?? '',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }
}
