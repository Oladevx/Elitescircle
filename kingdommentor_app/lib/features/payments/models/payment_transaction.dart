enum PaymentProvider { stripe, flutterwave, paystack }
enum PaymentStatus { pending, succeeded, failed, refunded, requires_action }

class PaymentTransaction {
  final String id;
  final String userId;
  final String programId;
  final PaymentProvider provider;
  final String providerTxId;
  final double amount;
  final String currency;
  final double platformFeeAmount;
  final double mentorAmount;
  final PaymentStatus status;
  final DateTime createdAt;

  PaymentTransaction({
    required this.id,
    required this.userId,
    required this.programId,
    required this.provider,
    required this.providerTxId,
    required this.amount,
    required this.currency,
    required this.platformFeeAmount,
    required this.mentorAmount,
    required this.status,
    required this.createdAt,
  });

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      programId: json['program_id'] as String,
      provider: PaymentProvider.values.firstWhere(
        (e) => e.name == (json['provider'] as String? ?? 'stripe'),
        orElse: () => PaymentProvider.stripe,
      ),
      providerTxId: json['provider_tx_id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      platformFeeAmount: (json['platform_fee_amount'] as num?)?.toDouble() ?? 0.0,
      mentorAmount: (json['mentor_amount'] as num?)?.toDouble() ?? 0.0,
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'pending'),
        orElse: () => PaymentStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
