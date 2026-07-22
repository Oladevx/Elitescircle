class Certificate {
  final String id;
  final String verificationCode;
  final String programId;
  final String studentId;
  final String mentorId;
  final String studentNameSnapshot;
  final String programTitleSnapshot;
  final String mentorNameSnapshot;
  final String mentorTitleSnapshot;
  final String pdfUrl;
  final String status;
  final DateTime issuedAt;

  Certificate({
    required this.id,
    required this.verificationCode,
    required this.programId,
    required this.studentId,
    required this.mentorId,
    required this.studentNameSnapshot,
    required this.programTitleSnapshot,
    required this.mentorNameSnapshot,
    required this.mentorTitleSnapshot,
    required this.pdfUrl,
    required this.status,
    required this.issuedAt,
  });

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      id: json['id'] as String,
      verificationCode: json['verification_code'] as String,
      programId: json['program_id'] as String,
      studentId: json['student_id'] as String,
      mentorId: json['mentor_id'] as String,
      studentNameSnapshot: json['student_name_snapshot'] as String? ?? '',
      programTitleSnapshot: json['program_title_snapshot'] as String? ?? '',
      mentorNameSnapshot: json['mentor_name_snapshot'] as String? ?? '',
      mentorTitleSnapshot: json['mentor_title_snapshot'] as String? ?? '',
      pdfUrl: json['pdf_url'] as String? ?? '',
      status: json['status'] as String? ?? 'issued',
      issuedAt: DateTime.parse(json['issued_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
