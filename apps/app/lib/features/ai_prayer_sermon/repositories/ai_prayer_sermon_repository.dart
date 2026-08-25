import 'package:elites_circle_app/features/ai_prayer_sermon/models/prayer_suggestion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiPrayerSermonRepository {
  AiPrayerSermonRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Generates scripture-anchored prayer points via the
  /// `generate_prayer_points` Postgres RPC (curated concordance +
  /// per-user daily usage limits enforced server-side).
  Future<PrayerSuggestion> generatePrayerPoints(String topic) async {
    final result = await _client.rpc<dynamic>(
      'generate_prayer_points',
      params: {'p_topic': topic},
    );

    if (result is Map<String, dynamic>) {
      return PrayerSuggestion.fromJson(result);
    }
    if (result is Map) {
      return PrayerSuggestion.fromJson(Map<String, dynamic>.from(result));
    }

    throw Exception('Unexpected response from prayer point service.');
  }

  Future<List<SermonSearchResult>> searchSermons(String query) async {
    final response = await _client
        .from('sermons')
        .select('*')
        .ilike('transcript_chunk', '%$query%');

    return (response as List).map((json) => SermonSearchResult.fromJson(json as Map<String, dynamic>)).toList();
  }
}
