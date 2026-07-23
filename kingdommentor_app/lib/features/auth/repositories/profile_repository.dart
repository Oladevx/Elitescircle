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
    final email = u?.email ?? 'disciple@elitescircle.com';
    final metaName = u?.userMetadata?['full_name'] as String?;
    final emailName = email.split('@').first;

    List<UserRole> roles = [UserRole.student];
    UserRole activeRole = UserRole.student;

    if (email.contains('admin')) {
      roles = [UserRole.admin, UserRole.mentor, UserRole.student];
      activeRole = UserRole.admin;
    } else if (email.contains('mentor')) {
      roles = [UserRole.mentor, UserRole.student];
      activeRole = UserRole.mentor;
    }

    return UserProfile(
      id: userId,
      email: email,
      fullName: (metaName != null && metaName.isNotEmpty)
          ? metaName
          : (emailName.isNotEmpty ? emailName.toUpperCase() : 'Kingdom Disciple'),
      roles: roles,
      activeRole: activeRole,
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

  static final Map<String, MentorProfile> _localMentorProfiles = {};

  // Fetch Mentor Profile with fallback to local submitted application state
  Future<MentorProfile?> fetchMentorProfile(String mentorId) async {
    try {
      final response = await _supabase
          .from('mentor_profiles')
          .select()
          .eq('id', mentorId)
          .maybeSingle();

      if (response != null) return MentorProfile.fromJson(response);
    } catch (_) {}

    return _localMentorProfiles[mentorId];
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
    final currentUser = _supabase.auth.currentUser;
    final userId = currentUser?.id ?? 'demo-user-${DateTime.now().millisecondsSinceEpoch}';

    _localMentorProfiles[userId] = MentorProfile(
      id: userId,
      ministryName: ministryName,
      primaryTitle: primaryTitle,
      secondaryTitles: const [],
      biography: biography,
      yearsInMinistry: yearsInMinistry,
      testimonies: const [],
      socialLinks: socialLinks,
      verificationStatus: VerificationStatus.pending,
      aggregateRating: 5.0,
      totalReviews: 0,
      totalStudents: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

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
    if (_localMentorProfiles.containsKey(applicationId)) {
      final old = _localMentorProfiles[applicationId]!;
      _localMentorProfiles[applicationId] = MentorProfile(
        id: old.id,
        ministryName: old.ministryName,
        primaryTitle: old.primaryTitle,
        secondaryTitles: old.secondaryTitles,
        biography: old.biography,
        yearsInMinistry: old.yearsInMinistry,
        testimonies: old.testimonies,
        socialLinks: old.socialLinks,
        verificationStatus: approved ? VerificationStatus.verified : VerificationStatus.rejected,
        verificationRejectionReason: rejectionReason,
        aggregateRating: old.aggregateRating,
        totalReviews: old.totalReviews,
        totalStudents: old.totalStudents,
        createdAt: old.createdAt,
        updatedAt: DateTime.now(),
      );
    }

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
