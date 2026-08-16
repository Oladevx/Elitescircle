import 'package:elites_circle_app/features/ai_assistant/models/ai_response.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiAssistantRepository {
  AiAssistantRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<AiResponse> askAssistant({
    required String mentorId,
    required String question,
  }) async {
    final response = await _client.rpc('match_mentor_teachings_vector', params: {
      'p_mentor_id': mentorId,
      'p_query_text': question,
      'p_match_count': 3,
    });

    final matches = response as List;
    if (matches.isEmpty) {
      return AiResponse(
        answer: 'I cannot find information regarding your question in your mentor\'s published teachings.',
        citations: [],
        mentorId: mentorId,
        grounded: false,
      );
    }

    final citations = matches.map((m) => AiCitation(
      lessonId: (m['lesson_id'] ?? '') as String,
      lessonTitle: (m['lesson_title'] ?? '') as String,
      chunkText: (m['chunk_text'] ?? '') as String,
    )).toList();

    final firstMatch = matches.first;

    return AiResponse(
      answer: 'Based strictly on your mentor\'s published curriculum:\n\n"${firstMatch['chunk_text']}"\n\n[Source: ${firstMatch['lesson_title']}]',
      citations: citations,
      mentorId: mentorId,
      grounded: true,
    );
  }

  Future<Map<String, dynamic>> runIsolationTest() async {
    throw UnimplementedError('Cross-mentor isolation testing requires the backend API endpoint to be wired.');
  }
}
