import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/ai/models/ai_message.dart';
import 'package:kingdommentor_app/features/ai/models/sermon_search_result.dart';
import 'package:kingdommentor_app/features/ai/repositories/ai_repository.dart';

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository(ref.watch(supabaseClientProvider));
});

final sermonVectorSearchProvider = FutureProvider.family<List<SermonSearchResult>, String>((ref, query) async {
  if (query.trim().isEmpty) return [];
  return ref.watch(aiRepositoryProvider).sermonVectorSearch(query);
});
