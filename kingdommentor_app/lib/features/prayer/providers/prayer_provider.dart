import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_request.dart';
import 'package:kingdommentor_app/features/prayer/repositories/prayer_repository.dart';

final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  return PrayerRepository(ref.watch(supabaseClientProvider));
});

final prayerAltarStreamProvider = StreamProvider.family<List<PrayerRequest>, PrayerCategory?>((ref, category) {
  return ref.watch(prayerRepositoryProvider).streamPrayerAltar(filterCategory: category);
});
