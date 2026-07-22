import 'package:kingdommentor_app/core/constants/enums.dart';
import 'package:kingdommentor_app/features/auth/models/user_profile.dart';
import 'package:kingdommentor_app/features/auth/models/student_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_application.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository(this._supabase);

  // Fetch Base Profile
  Future<UserProfile?> fetchUserProfile(String userId) async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  // Realtime Stream for Base Profile
  Stream<UserProfile?> streamUserProfile(String userId) {
    return _supabase
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((data) => data.isNotEmpty ? UserProfile.fromJson(data.first) : null);
  }

  // Fetch Student Profile
  Future<StudentProfile?> fetchStudentProfile(String userId) async {
    final response = await _supabase
        .from('student_profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return StudentProfile.fromJson(response);
  }

  // Fetch Mentor Profile
  Future<MentorProfile?> fetchMentorProfile(String mentorId) async {
    final response = await _supabase
        .from('mentor_profiles')
        .select()
        .eq('id', mentorId)
        .maybeSingle();

    if (response == null) return null;
    return MentorProfile.fromJson(response);
  }

  // Switch Role via RPC
  Future<void> switchActiveRole(UserRole newRole) async {
    await _supabase.rpc('switch_active_role', params: {
      'p_new_role': newRole.toDbString(),
    });
  }

  // Submit Mentor Application via RPC
  Future<String> submitMentorApplication({
    required String ministryName,
    required MentorTitle primaryTitle,
    required String biography,
    required int yearsInMinistry,
    required Map<String, dynamic> socialLinks,
    required String idDocumentUrl,
    String? recommendationLetterUrl,
    required String ministryWebsite,
  }) async {
    final response = await _supabase.rpc('submit_mentor_application', params: {
      'p_ministry_name': ministryName,
      'p_primary_title': primaryTitle.toDbString(),
      'p_biography': biography,
      'p_years_in_ministry': yearsInMinistry,
      'p_social_links': socialLinks,
      'p_id_document_url': idDocumentUrl,
      'p_recommendation_letter_url': recommendationLetterUrl,
      'p_ministry_website': ministryWebsite,
    });

    return response as String;
  }

  // Admin Review Application via RPC
  Future<void> reviewMentorApplication({
    required String applicationId,
    required bool approved,
    String? rejectionReason,
    String? adminNotes,
  }) async {
    await _supabase.rpc('review_mentor_application', params: {
      'p_application_id': applicationId,
      'p_approved': approved,
      'p_rejection_reason': rejectionReason,
      'p_admin_notes': adminNotes,
    });
  }

  // Admin Fetch Pending Verification Applications
  Future<List<MentorApplication>> fetchPendingApplications() async {
    final response = await _supabase
        .from('mentor_verification_applications')
        .select()
        .eq('status', 'pending')
        .order('submitted_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => MentorApplication.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
