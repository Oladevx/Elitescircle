import 'package:elites_circle_app/core/utils/safe_parse.dart';
class EventTicket {
  final String id;
  final String eventId;
  final String tierId;
  final String buyerId;
  final String ticketCode;
  final String qrCodeData;
  final DateTime? checkedInAt;
  final String status; // 'issued', 'checked_in', 'refunded'
  final DateTime createdAt;

  EventTicket({
    required this.id,
    required this.eventId,
    required this.tierId,
    required this.buyerId,
    required this.ticketCode,
    required this.qrCodeData,
    this.checkedInAt,
    required this.status,
    required this.createdAt,
  });

  factory EventTicket.fromJson(Map<String, dynamic> json) {
    return EventTicket(
      id: json['id'] as String,
      eventId: (json['event_id'] ?? json['eventId'] ?? '') as String,
      tierId: (json['tier_id'] ?? json['tierId'] ?? '') as String,
      buyerId: (json['buyer_id'] ?? json['buyerId'] ?? '') as String,
      ticketCode: (json['ticket_code'] ?? json['ticketCode'] ?? '') as String,
      qrCodeData: (json['qr_code_data'] ?? json['qrCodeData'] ?? '') as String,
      checkedInAt: json['checked_in_at'] != null ? safeParseDateTime(json['checked_in_at']) : null,
      status: json['status'] as String? ?? 'issued',
      createdAt: json['created_at'] != null ? safeParseDateTime(json['created_at']) : DateTime.now(),
    );
  }

  bool get isCheckedIn => status == 'checked_in';
  bool get isRefunded => status == 'refunded';
}
