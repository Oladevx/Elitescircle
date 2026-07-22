import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/learning/models/curriculum_module.dart';
import 'package:kingdommentor_app/features/learning/models/quiz.dart';

class LearningRepository {
  final SupabaseClient _supabase;
  final String _backendBaseUrl;

  LearningRepository(this._supabase, {String? backendBaseUrl})
      : _backendBaseUrl = backendBaseUrl ?? 'http://localhost:3000';

  // Fetch Full Curriculum for Program
  Future<List<CurriculumModule>> fetchProgramCurriculum(String programId) async {
    final response = await _supabase
        .from('curriculum_modules')
        .select('*, curriculum_lessons(*)')
        .eq('program_id', programId)
        .order('order_index', ascending: true);

    return (response as List<dynamic>)
        .map((e) => CurriculumModule.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fetch Presigned Playback URL from NestJS
  Future<String> fetchPlaybackUrl(String userId, String lessonId) async {
    final response = await http.get(
      Uri.parse('$_backendBaseUrl/api/v1/media/playback-url?userId=$userId&lessonId=$lessonId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get playback URL');
    }

    final data = jsonDecode(response.body);
    return data['playbackUrl'] as String;
  }

  // Update Lesson Progress (RPC)
  Future<bool> updateLessonProgress({
    required String lessonId,
    required int positionSeconds,
    required int watchSeconds,
    bool forceComplete = false,
  }) async {
    final response = await _supabase.rpc('update_lesson_progress', params: {
      'p_lesson_id': lessonId,
      'p_position_seconds': positionSeconds,
      'p_watch_seconds': watchSeconds,
      'p_force_complete': forceComplete,
    });

    final res = response as Map<String, dynamic>;
    return res['is_completed'] as bool? ?? false;
  }

  // Fetch Quiz Details
  Future<Quiz?> fetchQuizForLesson(String lessonId) async {
    final response = await _supabase
        .from('quizzes')
        .select('*, quiz_questions(*)')
        .eq('lesson_id', lessonId)
        .maybeSingle();

    if (response == null) return null;
    return Quiz.fromJson(response);
  }

  // Submit Quiz (RPC)
  Future<Map<String, dynamic>> submitQuiz(String quizId, Map<String, String> answers) async {
    final response = await _supabase.rpc('submit_quiz', params: {
      'p_quiz_id': quizId,
      'p_answers': answers,
    });

    return response as Map<String, dynamic>;
  }
}
