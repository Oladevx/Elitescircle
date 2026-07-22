import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/payments/models/payment_transaction.dart';
import 'package:kingdommentor_app/features/payments/models/mentor_earnings_summary.dart';

void main() {
  group('Phase 3 Payments Unit Tests', () {
    test('PaymentTransaction JSON parsing', () {
      final json = {
        'id': '33333333-3333-3333-3333-333333333333',
        'user_id': '11111111-1111-1111-1111-111111111111',
        'program_id': '22222222-2222-2222-2222-222222222222',
        'provider': 'stripe',
        'provider_tx_id': 'pi_3MtwBwLkdIwOJFLO1X',
        'amount': 100.0,
        'currency': 'USD',
        'platform_fee_amount': 10.0,
        'mentor_amount': 90.0,
        'status': 'succeeded',
        'created_at': '2026-01-01T00:00:00.000Z',
      };

      final tx = PaymentTransaction.fromJson(json);
      expect(tx.provider, PaymentProvider.stripe);
      expect(tx.status, PaymentStatus.succeeded);
      expect(tx.platformFeeAmount, 10.0);
      expect(tx.mentorAmount, 90.0);
    });

    test('MentorEarningsSummary calculation parsing', () {
      final json = {
        'total_revenue': 500.0,
        'platform_fee': 50.0,
        'net_earnings': 450.0,
        'pending_payout': 100.0,
        'available_for_payout': 350.0,
      };

      final summary = MentorEarningsSummary.fromJson(json);
      expect(summary.totalRevenue, 500.0);
      expect(summary.platformFee, 50.0);
      expect(summary.netEarnings, 450.0);
      expect(summary.availableForPayout, 350.0);
    });
  });
}
