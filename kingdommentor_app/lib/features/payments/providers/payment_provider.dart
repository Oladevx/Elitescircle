import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/payments/models/mentor_earnings_summary.dart';
import 'package:kingdommentor_app/features/payments/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(supabaseClientProvider));
});

final mentorEarningsProvider = FutureProvider<MentorEarningsSummary>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return MentorEarningsSummary(
      totalRevenue: 0.0,
      platformFee: 0.0,
      netEarnings: 0.0,
      pendingPayout: 0.0,
      availableForPayout: 0.0,
    );
  }
  return ref.watch(paymentRepositoryProvider).fetchMentorEarningsSummary(user.id);
});
