import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/live/models/live_session.dart';
import 'package:kingdommentor_app/features/live/repositories/live_repository.dart';

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  return LiveRepository(ref.watch(supabaseClientProvider));
});

final programLiveSessionsProvider = FutureProvider.family<List<LiveSession>, String>((ref, programId) async {
  return ref.watch(liveRepositoryProvider).fetchProgramLiveSessions(programId);
});

final liveSessionAccessProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, sessionId) async {
  return ref.watch(liveRepositoryProvider).getLiveSessionAccess(sessionId);
});
