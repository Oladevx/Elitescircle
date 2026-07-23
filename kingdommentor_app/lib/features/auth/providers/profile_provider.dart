import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/models/user_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_profile.dart';
import 'package:kingdommentor_app/features/auth/models/student_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_application.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/auth/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
});

// Future provider for current logged-in user profile (resilient against WebSocket delays)
final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  
  return ref.watch(profileRepositoryProvider).fetchUserProfile(user.id);
});

// Future provider for current student profile
final currentStudentProfileProvider = FutureProvider<StudentProfile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  
  return ref.watch(profileRepositoryProvider).fetchStudentProfile(user.id);
});

// Future provider for current mentor profile
final currentMentorProfileProvider = FutureProvider<MentorProfile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  
  return ref.watch(profileRepositoryProvider).fetchMentorProfile(user.id);
});

// Admin Pending Applications Provider
final pendingApplicationsProvider = FutureProvider<List<MentorApplication>>((ref) async {
  return ref.watch(profileRepositoryProvider).fetchPendingApplications();
});
