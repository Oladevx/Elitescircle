import 'package:elites_circle_app/features/ai_prayer_sermon/models/prayer_suggestion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiPrayerSermonRepository {
  AiPrayerSermonRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<PrayerSuggestion> generatePrayerPoints(String topic) async {
    throw UnimplementedError('AI prayer point generation is not yet wired to the backend AI service.');
  }

  Future<List<SermonSearchResult>> searchSermons(String query) async {
    final response = await _client
        .from('sermons')
        .select('*')
        .ilike('transcript_chunk', '%$query%');

    return (response as List).map((json) => SermonSearchResult.fromJson(json as Map<String, dynamic>)).toList();
  }
}
