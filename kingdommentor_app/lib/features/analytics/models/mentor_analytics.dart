class MentorAnalytics {
  final String mentorId;
  final int totalStudentsEnrolled;
  final int activeProgramsCount;
  final double netEarnings;
  final double curriculumCompletionRate;

  MentorAnalytics({
    required this.mentorId,
    required this.totalStudentsEnrolled,
    required this.activeProgramsCount,
    required this.netEarnings,
    required this.curriculumCompletionRate,
  });

  factory MentorAnalytics.fromJson(Map<String, dynamic> json) {
    return MentorAnalytics(
      mentorId: json['mentor_id'] as String,
      totalStudentsEnrolled: (json['total_students_enrolled'] as num?)?.toInt() ?? 0,
      activeProgramsCount: (json['active_programs_count'] as num?)?.toInt() ?? 0,
      netEarnings: (json['net_earnings'] as num?)?.toDouble() ?? 0.0,
      curriculumCompletionRate: (json['curriculum_completion_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
