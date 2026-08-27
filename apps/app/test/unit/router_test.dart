import 'package:flutter_test/flutter_test.dart';
import 'package:elites_circle_app/core/router/route_names.dart';

void main() {
  group('Route Names & Navigation Integrity Tests', () {
    test('All auth route constants are well-formed', () {
      expect(RouteNames.splash, '/');
      expect(RouteNames.login, '/login');
      expect(RouteNames.signup, '/signup');
      expect(RouteNames.verifyEmail, '/verify-email');
      expect(RouteNames.forgotPassword, '/forgot-password');
    });

    test('Student route tree paths are prefixed with /student', () {
      expect(RouteNames.studentHome, startsWith('/student/'));
      expect(RouteNames.studentMentors, startsWith('/student/'));
      expect(RouteNames.studentPrograms, startsWith('/student/'));
      expect(RouteNames.studentLearning, '/student/learning/:programId');
      expect(RouteNames.studentCommunity, '/student/community/:programId');
      expect(RouteNames.studentPrayerRoom, startsWith('/student/'));
      expect(RouteNames.studentProfile, startsWith('/student/'));
    });

    test('Mentor route tree paths are prefixed with /mentor', () {
      expect(RouteNames.mentorDashboard, startsWith('/mentor/'));
      expect(RouteNames.mentorPrograms, startsWith('/mentor/'));
      expect(RouteNames.mentorCohorts, startsWith('/mentor/'));
      expect(RouteNames.mentorStudents, startsWith('/mentor/'));
      expect(RouteNames.mentorPayouts, startsWith('/mentor/'));
      expect(RouteNames.mentorAnalytics, startsWith('/mentor/'));
    });

    test('Admin route tree paths are prefixed with /admin', () {
      expect(RouteNames.adminDashboard, startsWith('/admin/'));
      expect(RouteNames.adminUsers, startsWith('/admin/'));
      expect(RouteNames.adminVerification, startsWith('/admin/'));
      expect(RouteNames.adminAnalytics, startsWith('/admin/'));
    });
  });
}
