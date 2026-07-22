import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/analytics/models/platform_analytics.dart';
import 'package:kingdommentor_app/features/analytics/models/mentor_analytics.dart';
import 'package:kingdommentor_app/features/analytics/repositories/analytics_repository.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(ref.watch(supabaseClientProvider));
});

final adminPlatformAnalyticsProvider = FutureProvider<PlatformAnalytics>((ref) async {
  return ref.watch(analyticsRepositoryProvider).fetchAdminAnalytics();
});

final mentorPerformanceAnalyticsProvider = FutureProvider<MentorAnalytics>((ref) async {
  final user = ref.watch(currentUserProvider);
  return ref.watch(analyticsRepositoryProvider).fetchMentorAnalytics(user?.id);
});
