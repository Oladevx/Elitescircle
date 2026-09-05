import 'package:elites_circle_app/features/study_materials/models/study_materials.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudyMaterialsRepository {
  StudyMaterialsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<StudyMaterials> fetchStudyMaterials(String lessonId) async {
    final response = await _client
        .from('lesson_study_materials')
        .select('*')
        .eq('lesson_id', lessonId)
        .maybeSingle();

    if (response == null) {
      throw Exception('No study materials have been generated for this lesson yet.');
    }
    return StudyMaterials.fromJson(response);
  }
}
