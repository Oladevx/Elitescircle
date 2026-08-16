import 'package:elites_circle_app/features/security/models/security_health_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecurityRepository {
  SecurityRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<SecurityHealthStatus> fetchSecurityHealth() async {
    final response = await _client
        .from('security_audit_events')
        .select('count');

    final eventsCount = (response as List).length;
    return SecurityHealthStatus(
      status: 'MONITORING',
      rbacGuardCoverage: null,
      globalValidationPipe: null,
      rateLimitingRules: const {},
      securityEventsCount: eventsCount,
      auditTimestamp: DateTime.now().toIso8601String(),
    );
  }
}
