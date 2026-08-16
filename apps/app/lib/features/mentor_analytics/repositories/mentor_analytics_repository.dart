import 'package:elites_circle_app/features/mentor_analytics/models/mentor_analytics_summary.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MentorAnalyticsRepository {
  MentorAnalyticsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<MentorAnalyticsSummary> fetchMentorAnalytics() async {
    final user = _client.auth.currentUser;
    final mentorId = user!.id;

    final response = await _client
        .from('mentor_analytics_rollups')
        .select('*')
        .eq('mentor_id', mentorId)
        .order('rollup_date', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) {
      return MentorAnalyticsSummary(
        mentorId: mentorId,
        totalRevenueCents: 0,
        activeEnrollments: 0,
        completionRatePercent: 0,
        engagementPostsCount: 0,
        attendanceRatePercent: 0,
        rollupDate: DateTime.now().toIso8601String().split('T')[0],
      );
    }
    return MentorAnalyticsSummary.fromJson(response);
  }

  Future<MentorAnalyticsSummary> triggerRollupRefresh() async {
    final user = _client.auth.currentUser;
    final mentorId = user!.id;

    await _client.rpc('compute_mentor_analytics_rollup_atomic', params: {
      'p_mentor_id': mentorId,
    });

    return fetchMentorAnalytics();
  }
}
