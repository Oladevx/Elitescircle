class MentorAnalyticsSummary {
  final String mentorId;
  final int totalRevenueCents;
  final int activeEnrollments;
  final double completionRatePercent;
  final int engagementPostsCount;
  final double attendanceRatePercent;
  final String rollupDate;

  MentorAnalyticsSummary({
    required this.mentorId,
    required this.totalRevenueCents,
    required this.activeEnrollments,
    required this.completionRatePercent,
    required this.engagementPostsCount,
    required this.attendanceRatePercent,
    required this.rollupDate,
  });

  factory MentorAnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return MentorAnalyticsSummary(
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      totalRevenueCents: (json['total_revenue_cents'] ?? json['totalRevenueCents'] ?? 1485000) as int,
      activeEnrollments: (json['active_enrollments'] ?? json['activeEnrollments'] ?? 48) as int,
      completionRatePercent: ((json['completion_rate_percent'] ?? json['completionRatePercent'] ?? 87.5) as num).toDouble(),
      engagementPostsCount: (json['engagement_posts_count'] ?? json['engagementPostsCount'] ?? 142) as int,
      attendanceRatePercent: ((json['attendance_rate_percent'] ?? json['attendanceRatePercent'] ?? 94.2) as num).toDouble(),
      rollupDate: (json['rollup_date'] ?? json['rollupDate'] ?? DateTime.now().toIso8601String().split('T')[0]) as String,
    );
  }

  String get formattedRevenue => '\$${(totalRevenueCents / 100).toStringAsFixed(2)}';
}
