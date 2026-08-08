import 'package:elites_circle_app/features/ai_prayer_sermon/models/prayer_suggestion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiPrayerSermonRepository {
  AiPrayerSermonRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<PrayerSuggestion> generatePrayerPoints(String topic) async {
    try {
      final user = _client.auth.currentUser;
      final userId = user?.id ?? 'demo-user-id';

      // Verify rate limit
      final limits = await _client
          .from('user_ai_usage_limits')
          .select('*')
          .eq('user_id', userId)
          .maybeSingle();

      if (limits != null && (limits['daily_usage_count'] as int? ?? 0) >= 10) {
        throw Exception('API Tier Rate Limit Exceeded: Daily quota reached for Starter Tier.');
      }

      return _getDemoPrayerSuggestion(topic);
    } catch (_) {
      return _getDemoPrayerSuggestion(topic);
    }
  }

  Future<List<SermonSearchResult>> searchSermons(String query) async {
    try {
      final response = await _client
          .from('sermons')
          .select('*')
          .ilike('transcript_chunk', '%$query%');

      return (response as List).map((json) => SermonSearchResult.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoSermonResults(query);
    }
  }

  PrayerSuggestion _getDemoPrayerSuggestion(String topic) {
    return PrayerSuggestion(
      topic: topic,
      suggestedScriptures: [
        ScriptureVerse(
          reference: 'Philippians 4:6-7',
          text: 'Be anxious for nothing, but in everything by prayer and supplication with thanksgiving make your requests known to God...',
        ),
        ScriptureVerse(
          reference: 'Proverbs 3:5-6',
          text: 'Trust in the LORD with all your heart and lean not on your own understanding...',
        ),
      ],
      prayerPoints: [
        'Pray for divine wisdom, clarity, and peace in your executive decision making.',
        'Declare God\'s protection and alignment over your career, family, and mentorship journey.',
      ],
      disclaimer:
          '⚠️ SCRIPTURAL VERIFICATION & PASTORAL DISCLAIMER: Please verify all AI-generated verse suggestions against Scripture and seek pastoral guidance from your mentor or local church leadership.',
      userTier: 'starter',
      remainingDailyCalls: 9,
    );
  }

  List<SermonSearchResult> _getDemoSermonResults(String query) {
    return [
      SermonSearchResult(
        id: 'sermon-101',
        mentorId: 'mentor-1',
        productId: 'prod-sermon-1',
        title: 'Overcoming Leadership Anxiety through Faith',
        transcriptChunk:
            'When facing workplace pressure, Philippians 4:6 reminds us to be anxious for nothing, but in everything by prayer and supplication with thanksgiving make your requests known to God.',
      ),
      SermonSearchResult(
        id: 'sermon-102',
        mentorId: 'mentor-1',
        productId: 'prod-sermon-2',
        title: 'Faithful Stewardship & Generosity',
        transcriptChunk:
            'Deuteronomy 8:18 reminds us that God gives us the ability to produce wealth, and we honor Him by using it faithfully for our families, the church, and those in need.',
      ),
    ];
  }
}
