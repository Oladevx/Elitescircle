import 'package:kingdommentor_app/features/events/models/kingdom_event.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket_tier.dart';

enum TicketStatus { valid, used, cancelled }

class EventTicket {
  final String id;
  final String eventId;
  final String tierId;
  final String attendeeId;
  final String qrCodeToken;
  final TicketStatus status;
  final DateTime? checkedInAt;
  final KingdomEvent? event;
  final EventTicketTier? tier;

  EventTicket({
    required this.id,
    required this.eventId,
    required this.tierId,
    required this.attendeeId,
    required this.qrCodeToken,
    required this.status,
    this.checkedInAt,
    this.event,
    this.tier,
  });

  factory EventTicket.fromJson(Map<String, dynamic> json) {
    return EventTicket(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      tierId: json['tier_id'] as String,
      attendeeId: json['attendee_id'] as String,
      qrCodeToken: json['qr_code_token'] as String? ?? '',
      status: TicketStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'valid'),
        orElse: () => TicketStatus.valid,
      ),
      checkedInAt: json['checked_in_at'] != null ? DateTime.parse(json['checked_in_at'] as String) : null,
      event: json['kingdom_events'] != null ? KingdomEvent.fromJson(json['kingdom_events'] as Map<String, dynamic>) : null,
      tier: json['event_ticket_tiers'] != null ? EventTicketTier.fromJson(json['event_ticket_tiers'] as Map<String, dynamic>) : null,
    );
  }
}
