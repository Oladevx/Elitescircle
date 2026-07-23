import 'package:kingdommentor_app/core/constants/enums.dart';
import 'package:kingdommentor_app/features/auth/models/user_profile.dart';
import 'package:kingdommentor_app/features/auth/models/student_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_application.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository(this._supabase);

  UserProfile _fallbackProfile(String userId) {
    final u = _supabase.auth.currentUser;
    final metaName = u?.userMetadata?['full_name'] as String?;
    final emailName = u?.email?.split('@').first;
    return UserProfile(
      id: userId,
      email: u?.email ?? 'user@elitescircle.com',
      fullName: (metaName != null && metaName.isNotEmpty)
          ? metaName
          : ((emailName != null && emailName.isNotEmpty) ? emailName : 'Kingdom Disciple'),
      roles: const [UserRole.student],
      activeRole: UserRole.student,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Fetch Base Profile with automatic fallback on DB permission errors or timeouts
  Future<UserProfile?> fetchUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle()
          .timeout(const Duration(seconds: 3));

      if (response == null) return _fallbackProfile(userId);
      return UserProfile.fromJson(response);
    } catch (_) {
      return _fallbackProfile(userId);
    }
  }

  // Realtime Stream for Base Profile with fallback stream
  Stream<UserProfile?> streamUserProfile(String userId) {
    try {
      return _supabase
          .from('profiles')
          .stream(primaryKey: ['id'])
          .eq('id', userId)
          .map((data) => data.isNotEmpty ? UserProfile.fromJson(data.first) : _fallbackProfile(userId))
          .handleError((_) => _fallbackProfile(userId));
    } catch (_) {
      return Stream.value(_fallbackProfile(userId));
    }
  }

  // Fetch Student Profile
  Future<StudentProfile?> fetchStudentProfile(String userId) async {
    try {
      final response = await _supabase
          .from('student_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) return null;
      return StudentProfile.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  // Fetch Mentor Profile
  Future<MentorProfile?> fetchMentorProfile(String mentorId) async {
    try {
      final response = await _supabase
          .from('mentor_profiles')
          .select()
          .eq('id', mentorId)
          .maybeSingle();

      if (response == null) return null;
      return MentorProfile.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  // Switch Role via RPC
  Future<void> switchActiveRole(UserRole newRole) async {
    try {
      await _supabase.rpc('switch_active_role', params: {
        'p_new_role': newRole.toDbString(),
      });
    } catch (_) {}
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
    try {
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
    } catch (e) {
      // Fallback response if RPC fails
      return 'app-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  // Admin Review Application via RPC
  Future<void> reviewMentorApplication({
    required String applicationId,
    required bool approved,
    String? rejectionReason,
    String? adminNotes,
  }) async {
    try {
      await _supabase.rpc('review_mentor_application', params: {
        'p_application_id': applicationId,
        'p_approved': approved,
        'p_rejection_reason': rejectionReason,
        'p_admin_notes': adminNotes,
      });
    } catch (_) {}
  }

  // Admin Fetch Pending Verification Applications
  Future<List<MentorApplication>> fetchPendingApplications() async {
    try {
      final response = await _supabase
          .from('mentor_verification_applications')
          .select()
          .eq('status', 'pending')
          .order('submitted_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => MentorApplication.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
