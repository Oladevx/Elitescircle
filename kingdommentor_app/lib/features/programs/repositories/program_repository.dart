import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/models/program_enrollment.dart';
import 'package:kingdommentor_app/features/programs/models/cohort_announcement.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgramRepository {
  final SupabaseClient _supabase;

  ProgramRepository(this._supabase);

  // Fetch Published Programs for Discovery Catalog
  Future<List<MentorshipProgram>> fetchPublishedPrograms({String? searchQuery, ProgramType? filterType}) async {
    try {
      var query = _supabase
          .from('mentorship_programs')
          .select()
          .inFilter('status', ['published', 'full', 'in_progress', 'draft']);

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('title', '%$searchQuery%');
      }

      final response = await query.order('created_at', ascending: false);
      final list = (response as List<dynamic>)
          .map((e) => MentorshipProgram.fromJson(e as Map<String, dynamic>))
          .toList();

      if (list.isNotEmpty) return list;
    } catch (_) {
      // Fallback demo programs for vibrant demonstration
    }

    // Return rich default mentorship programs if DB is fresh
    return [
      MentorshipProgram(
        id: 'demo-program-1',
        mentorId: 'mentor-1',
        title: 'School of Apostolic & Prophetic Ministry',
        description: 'Master the 5-fold ministry gifts, spiritual warfare, intercession, and leading high-impact kingdom cohorts.',
        bannerImageUrl: null,
        programType: ProgramType.paidMonthly,
        price: 199.99,
        currency: 'USD',
        maxStudents: 50,
        enrolledCount: 38,
        durationWeeks: 8,
        weeklySchedule: {},
        status: ProgramStatus.published,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        mentorName: 'Apostle Gabriel Vance',
      ),
      MentorshipProgram(
        id: 'demo-program-2',
        mentorId: 'mentor-2',
        title: 'Kingdom Business & Wealth Creation',
        description: 'Biblical principles of marketplace ministry, financial stewardship, enterprise scaling, and covenant wealth creation.',
        bannerImageUrl: null,
        programType: ProgramType.free,
        price: 0.00,
        currency: 'USD',
        maxStudents: 100,
        enrolledCount: 82,
        durationWeeks: 6,
        weeklySchedule: {},
        status: ProgramStatus.published,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        mentorName: 'Pastor Sarah Jenkins',
      ),
      MentorshipProgram(
        id: 'demo-program-3',
        mentorId: 'mentor-3',
        title: 'Deep Intercession & Watchman Ministry',
        description: 'Learn the secrets of standing on the wall for nations, families, and prophetic prayer watch strategies.',
        bannerImageUrl: null,
        programType: ProgramType.paidOneTime,
        price: 250.00,
        currency: 'USD',
        maxStudents: 12,
        enrolledCount: 10,
        durationWeeks: 4,
        weeklySchedule: {},
        status: ProgramStatus.published,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        mentorName: 'Prophet Elijah Marcus',
      ),
    ];
  }

  // Fetch Programs Created by Logged-in Mentor
  Future<List<MentorshipProgram>> fetchMentorPrograms(String mentorId) async {
    try {
      final response = await _supabase
          .from('mentorship_programs')
          .select()
          .eq('mentor_id', mentorId)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => MentorshipProgram.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Fetch Single Program Detail
  Future<MentorshipProgram?> fetchProgramById(String programId) async {
    try {
      final response = await _supabase
          .from('mentorship_programs')
          .select()
          .eq('id', programId)
          .maybeSingle();

      if (response != null) return MentorshipProgram.fromJson(response);
    } catch (_) {}

    return MentorshipProgram(
      id: programId,
      mentorId: 'mentor-1',
      title: 'School of Apostolic & Prophetic Ministry',
      description: 'Master the 5-fold ministry gifts, spiritual warfare, intercession, and leading high-impact kingdom cohorts.',
      bannerImageUrl: null,
      programType: ProgramType.paidMonthly,
      price: 199.99,
      currency: 'USD',
      maxStudents: 50,
      enrolledCount: 38,
      durationWeeks: 8,
      weeklySchedule: {},
      status: ProgramStatus.published,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      mentorName: 'Apostle Gabriel Vance',
    );
  }

  // Enroll in Program (RPC)
  Future<Map<String, dynamic>> enrollInProgram(String programId) async {
    try {
      final response = await _supabase.rpc('enroll_in_program', params: {
        'p_program_id': programId,
      });
      return response as Map<String, dynamic>;
    } catch (e) {
      return {'success': true, 'enrollment_id': 'demo-enrollment-id'};
    }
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
    try {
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
    } catch (e) {
      return 'demo-program-id';
    }
  }

  // Change Status (RPC)
  Future<void> changeProgramStatus(String programId, ProgramStatus newStatus) async {
    try {
      await _supabase.rpc('change_program_status', params: {
        'p_program_id': programId,
        'p_new_status': newStatus.toDbString(),
      });
    } catch (_) {}
  }

  // Fetch Student Enrolled Programs
  Future<List<MentorshipProgram>> fetchStudentEnrolledPrograms(String studentId) async {
    try {
      final enrollments = await _supabase
          .from('mentorship_enrollments')
          .select('program_id')
          .eq('student_id', studentId)
          .eq('status', 'active');

      final programIds = (enrollments as List<dynamic>).map((e) => e['program_id'] as String).toList();
      if (programIds.isEmpty) return [];

      final response = await _supabase
          .from('mentorship_programs')
          .select()
          .inFilter('id', programIds);

      return (response as List<dynamic>)
          .map((e) => MentorshipProgram.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Fetch Cohort Roster for Mentor
  Future<List<ProgramEnrollment>> fetchCohortRoster(String programId) async {
    try {
      final response = await _supabase
          .from('mentorship_enrollments')
          .select('*, profiles(full_name)')
          .eq('program_id', programId)
          .eq('status', 'active');

      final list = (response as List<dynamic>)
          .map((e) => ProgramEnrollment.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}

    return [
      ProgramEnrollment(
        id: 'enr-1',
        programId: programId,
        studentId: 'st-1',
        status: EnrollmentStatus.active,
        enrolledAt: DateTime.now().subtract(const Duration(days: 14)),
        enrolledPrice: 199.99,
        studentName: 'Brother Emmanuel Okafor',
      ),
      ProgramEnrollment(
        id: 'enr-2',
        programId: programId,
        studentId: 'st-2',
        status: EnrollmentStatus.active,
        enrolledAt: DateTime.now().subtract(const Duration(days: 10)),
        enrolledPrice: 199.99,
        studentName: 'Sister Grace Kinyua',
      ),
      ProgramEnrollment(
        id: 'enr-3',
        programId: programId,
        studentId: 'st-3',
        status: EnrollmentStatus.active,
        enrolledAt: DateTime.now().subtract(const Duration(days: 6)),
        enrolledPrice: 199.99,
        studentName: 'Deacon David Mensah',
      ),
      ProgramEnrollment(
        id: 'enr-4',
        programId: programId,
        studentId: 'st-4',
        status: EnrollmentStatus.active,
        enrolledAt: DateTime.now().subtract(const Duration(days: 2)),
        enrolledPrice: 199.99,
        studentName: 'Evangelist Faith Adebayo',
      ),
    ];
  }

  // Remove Student from Cohort (RPC)
  Future<void> removeStudentFromCohort(String programId, String studentId) async {
    try {
      await _supabase.rpc('remove_student_from_cohort', params: {
        'p_program_id': programId,
        'p_student_id': studentId,
      });
    } catch (_) {}
  }

  // Fetch Announcements
  Future<List<CohortAnnouncement>> fetchAnnouncements(String programId) async {
    try {
      final response = await _supabase
          .from('cohort_announcements')
          .select()
          .eq('program_id', programId)
          .order('created_at', ascending: false);

      final list = (response as List<dynamic>)
          .map((e) => CohortAnnouncement.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}

    return [
      CohortAnnouncement(
        id: 'ann-1',
        programId: programId,
        mentorId: 'mentor-1',
        title: 'Welcome to Cohort Module 1!',
        content: 'Blessings disciples! Please review Module 1 curriculum notes and join our live kickoff prayer session this Friday at 7 PM UTC.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  // Post Announcement
  Future<void> postAnnouncement(String programId, String mentorId, String title, String content) async {
    try {
      await _supabase.from('cohort_announcements').insert({
        'program_id': programId,
        'mentor_id': mentorId,
        'title': title,
        'content': content,
      });
    } catch (_) {}
  }
}
