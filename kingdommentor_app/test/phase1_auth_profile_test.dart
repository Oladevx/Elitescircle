import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/core/constants/enums.dart';
import 'package:kingdommentor_app/features/auth/models/user_profile.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_profile.dart';

void main() {
  group('Phase 1 Auth & Profile Unit Tests', () {
    test('UserRole parsing and extension properties', () {
      expect(UserRoleExtension.fromDbString('mentor'), UserRole.mentor);
      expect(UserRoleExtension.fromDbString('student'), UserRole.student);
      expect(UserRoleExtension.fromDbString('admin'), UserRole.admin);
      expect(UserRole.mentor.toDbString(), 'mentor');
    });

    test('MentorTitle mapping', () {
      expect(MentorTitleExtension.fromDbString('pastor'), MentorTitle.pastor);
      expect(MentorTitleExtension.fromDbString('apostle'), MentorTitle.apostle);
      expect(MentorTitle.pastor.displayName, 'Pastor');
    });

    test('VerificationStatus State Machine transitions', () {
      expect(VerificationStatusExtension.fromDbString('unverified'), VerificationStatus.unverified);
      expect(VerificationStatusExtension.fromDbString('pending'), VerificationStatus.pending);
      expect(VerificationStatusExtension.fromDbString('verified'), VerificationStatus.verified);
      expect(VerificationStatusExtension.fromDbString('rejected'), VerificationStatus.rejected);
    });

    test('UserProfile JSON serialization and role detection', () {
      final json = {
        'id': '11111111-1111-1111-1111-111111111111',
        'email': 'mentor@kingdom.org',
        'full_name': 'Apostle John',
        'roles': ['student', 'mentor'],
        'active_role': 'mentor',
        'created_at': '2026-01-01T00:00:00.000Z',
        'updated_at': '2026-01-01T00:00:00.000Z',
      };

      final profile = UserProfile.fromJson(json);
      expect(profile.isMentor, true);
      expect(profile.isAdmin, false);
      expect(profile.activeRole, UserRole.mentor);
    });
  });
}
