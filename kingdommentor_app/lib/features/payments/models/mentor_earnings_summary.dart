class MentorEarningsSummary {
  final double totalRevenue;
  final double platformFee;
  final double netEarnings;
  final double pendingPayout;
  final double availableForPayout;

  MentorEarningsSummary({
    required this.totalRevenue,
    required this.platformFee,
    required this.netEarnings,
    required this.pendingPayout,
    required this.availableForPayout,
  });

  factory MentorEarningsSummary.fromJson(Map<String, dynamic> json) {
    return MentorEarningsSummary(
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platform_fee'] as num?)?.toDouble() ?? 0.0,
      netEarnings: (json['net_earnings'] as num?)?.toDouble() ?? 0.0,
      pendingPayout: (json['pending_payout'] as num?)?.toDouble() ?? 0.0,
      availableForPayout: (json['available_for_payout'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
