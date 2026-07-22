import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/models/program_enrollment.dart';
import 'package:kingdommentor_app/features/programs/models/cohort_announcement.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgramRepository {
  final SupabaseClient _supabase;

  ProgramRepository(this._supabase);

  // Fetch Published Programs for Discovery Catalog
  Future<List<MentorshipProgram>> fetchPublishedPrograms({String? searchQuery, ProgramType? filterType}) async {
    var query = _supabase
        .from('mentorship_programs')
        .select('*, mentor_profiles(ministry_name)')
        .inFilter('status', ['published', 'full']);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('title', '%$searchQuery%');
    }

    if (filterType != null) {
      query = query.eq('program_type', filterType.toDbString());
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List<dynamic>)
        .map((e) => MentorshipProgram.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fetch Programs Created by Logged-in Mentor
  Future<List<MentorshipProgram>> fetchMentorPrograms(String mentorId) async {
    final response = await _supabase
        .from('mentorship_programs')
        .select()
        .eq('mentor_id', mentorId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => MentorshipProgram.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fetch Single Program Detail
  Future<MentorshipProgram?> fetchProgramById(String programId) async {
    final response = await _supabase
        .from('mentorship_programs')
        .select('*, mentor_profiles(ministry_name)')
        .eq('id', programId)
        .maybeSingle();

    if (response == null) return null;
    return MentorshipProgram.fromJson(response);
  }

  // Enroll in Program (RPC)
  Future<Map<String, dynamic>> enrollInProgram(String programId) async {
    final response = await _supabase.rpc('enroll_in_program', params: {
      'p_program_id': programId,
    });
    return response as Map<String, dynamic>;
  }

  // Create or Update Program (RPC)
  Future<String> createOrUpdateProgram({
    String? programId,
    required String title,
    required String description,
    required ProgramType programType,
    required double price,
    required int maxStudents,
    required int durationWeeks,
    required Map<String, dynamic> weeklySchedule,
    String? bannerImageUrl,
  }) async {
    final response = await _supabase.rpc('create_or_update_program', params: {
      'p_program_id': programId,
      'p_title': title,
      'p_description': description,
      'p_program_type': programType.toDbString(),
      'p_price': price,
      'p_max_students': maxStudents,
      'p_duration_weeks': durationWeeks,
      'p_weekly_schedule': weeklySchedule,
      'p_banner_image_url': bannerImageUrl,
    });
    return response as String;
  }

  // Change Status (RPC)
  Future<void> changeProgramStatus(String programId, ProgramStatus newStatus) async {
    await _supabase.rpc('change_program_status', params: {
      'p_program_id': programId,
      'p_new_status': newStatus.toDbString(),
    });
  }

  // Fetch Student Enrolled Programs
  Future<List<MentorshipProgram>> fetchStudentEnrolledPrograms(String studentId) async {
    final enrollments = await _supabase
        .from('mentorship_enrollments')
        .select('program_id')
        .eq('student_id', studentId)
        .eq('status', 'active');

    final programIds = (enrollments as List<dynamic>).map((e) => e['program_id'] as String).toList();
    if (programIds.isEmpty) return [];

    final response = await _supabase
        .from('mentorship_programs')
        .select('*, mentor_profiles(ministry_name)')
        .inFilter('id', programIds);

    return (response as List<dynamic>)
        .map((e) => MentorshipProgram.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fetch Cohort Roster for Mentor
  Future<List<ProgramEnrollment>> fetchCohortRoster(String programId) async {
    final response = await _supabase
        .from('mentorship_enrollments')
        .select('*, profiles(full_name)')
        .eq('program_id', programId)
        .eq('status', 'active');

    return (response as List<dynamic>)
        .map((e) => ProgramEnrollment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Remove Student from Cohort (RPC)
  Future<void> removeStudentFromCohort(String programId, String studentId) async {
    await _supabase.rpc('remove_student_from_cohort', params: {
      'p_program_id': programId,
      'p_student_id': studentId,
    });
  }

  // Fetch Announcements
  Future<List<CohortAnnouncement>> fetchAnnouncements(String programId) async {
    final response = await _supabase
        .from('cohort_announcements')
        .select()
        .eq('program_id', programId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => CohortAnnouncement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Post Announcement
  Future<void> postAnnouncement(String programId, String mentorId, String title, String content) async {
    await _supabase.from('cohort_announcements').insert({
      'program_id': programId,
      'mentor_id': mentorId,
      'title': title,
      'content': content,
    });
  }
}
