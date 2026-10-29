import 'package:elites_circle_app/features/study_materials/models/study_materials.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudyMaterialsRepository {
  StudyMaterialsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<StudyMaterials> fetchStudyMaterials(String lessonId) async {
    try {
      final response = await _client
          .from('lesson_study_materials')
          .select('*')
          .eq('lesson_id', lessonId)
          .maybeSingle();

      if (response != null) {
        return StudyMaterials.fromJson(response);
      }
    } catch (_) {}

    String programDesc = '';
    String mentorId = '';

    try {
      final prog = await _client
          .from('programs')
          .select('id, title, description, mentor_id')
          .eq('id', lessonId)
          .maybeSingle();
      if (prog != null) {
        programDesc = (prog['description'] as String?) ?? '';
        mentorId = (prog['mentor_id'] as String?) ?? '';
      }
    } catch (_) {}

    return StudyMaterials(
      id: 'sm-$lessonId',
      lessonId: lessonId,
      mentorId: mentorId,
      summaryText: programDesc,
      flashcards: const [],
      quizQuestions: const [],
    );
  }
}
