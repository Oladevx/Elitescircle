import 'package:elites_circle_app/features/admin_analytics/models/platform_analytics_summary.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAnalyticsRepository {
  AdminAnalyticsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<PlatformAnalyticsSummary> fetchPlatformAnalytics() async {
    final response = await _client
        .from('platform_analytics_rollups')
        .select('*')
        .order('rollup_date', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) {
      return PlatformAnalyticsSummary(
        rollupDate: DateTime.now().toIso8601String().split('T')[0],
        totalUsers: 0,
        totalMentors: 0,
        totalStudents: 0,
        platformGrossRevenueCents: 0,
        platformNetFeeCents: 0,
        verificationQueuePending: 0,
        verificationThroughputApproved: 0,
        growthRatePercent: 0,
      );
    }
    return PlatformAnalyticsSummary.fromJson(response);
  }

  Future<PlatformAnalyticsSummary> triggerPlatformRollup() async {
    await _client.rpc('compute_platform_analytics_rollup_atomic');
    return fetchPlatformAnalytics();
  }
}
