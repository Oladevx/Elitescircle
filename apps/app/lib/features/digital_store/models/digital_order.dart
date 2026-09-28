import 'package:elites_circle_app/core/utils/safe_parse.dart';
class DigitalOrder {
  final String id;
  final String productId;
  final String buyerId;
  final String mentorId;
  final int amountCents;
  final int platformFeeCents;
  final int mentorPayoutCents;
  final String status; // 'pending', 'paid', 'refunded'
  final DateTime createdAt;

  DigitalOrder({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.mentorId,
    required this.amountCents,
    required this.platformFeeCents,
    required this.mentorPayoutCents,
    required this.status,
    required this.createdAt,
  });

  factory DigitalOrder.fromJson(Map<String, dynamic> json) {
    return DigitalOrder(
      id: json['id'] as String,
      productId: (json['product_id'] ?? json['productId'] ?? '') as String,
      buyerId: (json['buyer_id'] ?? json['buyerId'] ?? '') as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      amountCents: (json['amount_cents'] ?? json['amountCents'] ?? 0) as int,
      platformFeeCents: (json['platform_fee_cents'] ?? json['platformFeeCents'] ?? 0) as int,
      mentorPayoutCents: (json['mentor_payout_cents'] ?? json['mentorPayoutCents'] ?? 0) as int,
      status: json['status'] as String? ?? 'paid',
      createdAt: json['created_at'] != null ? safeParseDateTime(json['created_at']) : DateTime.now(),
    );
  }
}
