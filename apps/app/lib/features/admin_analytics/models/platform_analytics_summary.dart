import 'package:elites_circle_app/core/utils/safe_parse.dart';

class PlatformAnalyticsSummary {
  final String rollupDate;
  final int totalUsers;
  final int totalMentors;
  final int totalStudents;
  final int platformGrossRevenueCents;
  final int platformNetFeeCents;
  final int verificationQueuePending;
  final int verificationThroughputApproved;
  final double growthRatePercent;

  PlatformAnalyticsSummary({
    required this.rollupDate,
    required this.totalUsers,
    required this.totalMentors,
    required this.totalStudents,
    required this.platformGrossRevenueCents,
    required this.platformNetFeeCents,
    required this.verificationQueuePending,
    required this.verificationThroughputApproved,
    required this.growthRatePercent,
  });

  factory PlatformAnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return PlatformAnalyticsSummary(
      rollupDate: (json['rollup_date'] ?? json['rollupDate'] ?? DateTime.now().toIso8601String().split('T')[0]) as String,
      totalUsers: (json['total_users'] ?? json['totalUsers'] ?? 0) as int,
      totalMentors: (json['total_mentors'] ?? json['totalMentors'] ?? 0) as int,
      totalStudents: (json['total_students'] ?? json['totalStudents'] ?? 0) as int,
      platformGrossRevenueCents: (json['platform_gross_revenue_cents'] ?? json['platformGrossRevenueCents'] ?? 0) as int,
      platformNetFeeCents: (json['platform_net_fee_cents'] ?? json['platformNetFeeCents'] ?? 0) as int,
      verificationQueuePending: (json['verification_queue_pending'] ?? json['verificationQueuePending'] ?? 0) as int,
      verificationThroughputApproved: (json['verification_throughput_approved'] ?? json['verificationThroughputApproved'] ?? 0) as int,
      growthRatePercent: ((json['growth_rate_percent'] ?? json['growthRatePercent'] ?? 0.0) as num).toDouble(),
    );
  }

  String get formattedGrossRevenue => formatCents(platformGrossRevenueCents);
  String get formattedNetFee => formatCents(platformNetFeeCents);
}
