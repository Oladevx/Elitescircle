import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/analytics/models/platform_analytics.dart';
import 'package:kingdommentor_app/features/analytics/models/mentor_analytics.dart';

void main() {
  group('Phase 12 Analytics Unit Tests', () {
    test('PlatformAnalytics Financial Math & JSON Parsing', () {
      final json = {
        'total_registered_users': 1500,
        'total_verified_mentors': 45,
        'total_active_cohorts': 30,
        'total_gross_revenue': 100000.0,
        'total_platform_fee_retained': 10000.0,
        'total_mentor_payouts_reserved': 90000.0,
      };

      final analytics = PlatformAnalytics.fromJson(json);
      expect(analytics.totalGrossRevenue, 100000.0);
      expect(analytics.totalPlatformFeeRetained, 10000.0); // 10%
      expect(analytics.totalMentorPayoutsReserved, 90000.0); // 90%
    });

    test('MentorAnalytics JSON Parsing', () {
      final json = {
        'mentor_id': '11111111-1111-1111-1111-111111111111',
        'total_students_enrolled': 120,
        'active_programs_count': 4,
        'net_earnings': 10800.0,
        'curriculum_completion_rate': 87.5,
      };

      final mentorAnalytics = MentorAnalytics.fromJson(json);
      expect(mentorAnalytics.netEarnings, 10800.0);
      expect(mentorAnalytics.curriculumCompletionRate, 87.5);
    });
  });
}
