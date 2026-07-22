import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/learning/models/curriculum_module.dart';
import 'package:kingdommentor_app/features/learning/models/quiz.dart';
import 'package:kingdommentor_app/features/learning/repositories/learning_repository.dart';

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return LearningRepository(ref.watch(supabaseClientProvider));
});

final programCurriculumProvider = FutureProvider.family<List<CurriculumModule>, String>((ref, programId) async {
  return ref.watch(learningRepositoryProvider).fetchProgramCurriculum(programId);
});

final lessonQuizProvider = FutureProvider.family<Quiz?, String>((ref, lessonId) async {
  return ref.watch(learningRepositoryProvider).fetchQuizForLesson(lessonId);
});
