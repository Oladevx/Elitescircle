import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/models/program_enrollment.dart';
import 'package:kingdommentor_app/features/programs/models/cohort_announcement.dart';
import 'package:kingdommentor_app/features/programs/repositories/program_repository.dart';

final programRepositoryProvider = Provider<ProgramRepository>((ref) {
  return ProgramRepository(ref.watch(supabaseClientProvider));
});

// Published Programs Catalog Provider
final publishedProgramsProvider = FutureProvider.family<List<MentorshipProgram>, String?>((ref, searchQuery) async {
  return ref.watch(programRepositoryProvider).fetchPublishedPrograms(searchQuery: searchQuery);
});

// Mentor's Own Created Programs Provider
final mentorProgramsProvider = FutureProvider<List<MentorshipProgram>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(programRepositoryProvider).fetchMentorPrograms(user.id);
});

// Student's Enrolled Programs Provider
final studentEnrolledProgramsProvider = FutureProvider<List<MentorshipProgram>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(programRepositoryProvider).fetchStudentEnrolledPrograms(user.id);
});

// Cohort Roster Provider
final cohortRosterProvider = FutureProvider.family<List<ProgramEnrollment>, String>((ref, programId) async {
  return ref.watch(programRepositoryProvider).fetchCohortRoster(programId);
});

// Cohort Announcements Provider
final cohortAnnouncementsProvider = FutureProvider.family<List<CohortAnnouncement>, String>((ref, programId) async {
  return ref.watch(programRepositoryProvider).fetchAnnouncements(programId);
});
