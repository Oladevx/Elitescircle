class SecurityHealthStatus {
  final String status;
  final String? rbacGuardCoverage;
  final String? globalValidationPipe;
  final Map<String, dynamic> rateLimitingRules;
  final int securityEventsCount;
  final String auditTimestamp;

  const SecurityHealthStatus({
    required this.status,
    required this.rbacGuardCoverage,
    required this.globalValidationPipe,
    required this.rateLimitingRules,
    required this.securityEventsCount,
    required this.auditTimestamp,
  });

  factory SecurityHealthStatus.fromJson(Map<String, dynamic> json) {
    return SecurityHealthStatus(
      status: json['status'] as String? ?? 'SECURE',
      rbacGuardCoverage: json['rbacGuardCoverage'] as String? ?? '100%',
      globalValidationPipe: json['globalValidationPipe'] as String? ?? 'ENABLED',
      rateLimitingRules: json['rateLimitingRules'] as Map<String, dynamic>? ?? {},
      securityEventsCount: json['securityEventsCount'] as int? ?? 2,
      auditTimestamp: json['auditTimestamp'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}
