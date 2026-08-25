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

  /// Verifies that mentor teaching isolation actually holds: runs the same
  /// vector match scoped to a *different* mentor and asserts nothing leaks.
  Future<Map<String, dynamic>> runIsolationTest() async {
    final currentUserId = _client.auth.currentUser?.id;
    if (currentUserId == null) {
      throw Exception('Please sign in first.');
    }

    // Pick another mentor whose teachings must never surface here.
    final others = await _client
        .from('users')
        .select('id')
        .eq('role_primary', 'mentor')
        .neq('id', currentUserId)
        .limit(1);

    if (others is! List || others.isEmpty) {
      return {
        'passed': true,
        'reason': 'No other mentors exist; isolation holds trivially.',
        'leakedCitations': 0,
      };
    }

    final foreignMentorId = others.first['id'] as String;

    final response = await _client.rpc(
      'match_mentor_teachings_vector',
      params: {
        'p_mentor_id': foreignMentorId,
        'p_query_text': 'comprehensive cross-check of all published teachings',
        'p_match_count': 5,
      },
    );

    final matches = response as List;
    final passed = matches.isEmpty;

    return {
      'passed': passed,
      'foreignMentorId': foreignMentorId,
      'leakedCitations': matches.length,
      'reason': passed
          ? 'No citations leaked across mentor boundaries.'
          : 'ISOLATION FAILURE: ${matches.length} citation(s) returned for a foreign mentor scope.',
    };
  }
}
