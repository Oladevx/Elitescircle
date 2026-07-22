class PlatformAnalytics {
  final int totalRegisteredUsers;
  final int totalVerifiedMentors;
  final int totalActiveCohorts;
  final double totalGrossRevenue;
  final double totalPlatformFeeRetained;
  final double totalMentorPayoutsReserved;

  PlatformAnalytics({
    required this.totalRegisteredUsers,
    required this.totalVerifiedMentors,
    required this.totalActiveCohorts,
    required this.totalGrossRevenue,
    required this.totalPlatformFeeRetained,
    required this.totalMentorPayoutsReserved,
  });

  factory PlatformAnalytics.fromJson(Map<String, dynamic> json) {
    return PlatformAnalytics(
      totalRegisteredUsers: (json['total_registered_users'] as num?)?.toInt() ?? 0,
      totalVerifiedMentors: (json['total_verified_mentors'] as num?)?.toInt() ?? 0,
      totalActiveCohorts: (json['total_active_cohorts'] as num?)?.toInt() ?? 0,
      totalGrossRevenue: (json['total_gross_revenue'] as num?)?.toDouble() ?? 0.0,
      totalPlatformFeeRetained: (json['total_platform_fee_retained'] as num?)?.toDouble() ?? 0.0,
      totalMentorPayoutsReserved: (json['total_mentor_payouts_reserved'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
