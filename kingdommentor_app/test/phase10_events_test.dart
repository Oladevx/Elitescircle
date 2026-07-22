import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/events/models/kingdom_event.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket_tier.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket.dart';

void main() {
  group('Phase 10 Events & Ticketing Unit Tests', () {
    test('KingdomEvent Format Parsing', () {
      final json = {
        'id': '30303030-3030-3030-3030-303030303030',
        'host_mentor_id': '11111111-1111-1111-1111-111111111111',
        'title': 'Global Apostolic Worship & Prayer Summit 2026',
        'description': '3 Days of intensive worship, prayer, and prophetic activation.',
        'event_format': 'hybrid',
        'venue_name': 'Kingdom Worship Center & Jitsi Stream',
        'start_time': '2026-06-01T10:00:00.000Z',
        'end_time': '2026-06-03T18:00:00.000Z',
        'is_published': true,
      };

      final event = KingdomEvent.fromJson(json);
      expect(event.eventFormat, EventFormat.hybrid);
      expect(event.venueName, 'Kingdom Worship Center & Jitsi Stream');
    });

    test('EventTicketTier Capacity Rules', () {
      final json = {
        'id': '40404040-4040-4040-4040-404040404040',
        'event_id': '30303030-3030-3030-3030-303030303030',
        'tier_name': 'VIP Pass',
        'price': 50.0,
        'capacity': 10,
        'tickets_sold': 10,
      };

      final tier = EventTicketTier.fromJson(json);
      expect(tier.isSoldOut, true);
    });

    test('EventTicket QR Token Parsing', () {
      final json = {
        'id': '50505050-5050-5050-5050-505050505050',
        'event_id': '30303030-3030-3030-3030-303030303030',
        'tier_id': '40404040-4040-4040-4040-404040404040',
        'attendee_id': '22222222-2222-2222-2222-222222222222',
        'qr_code_token': 'TKT-2026-X8Y9Z0',
        'status': 'valid',
      };

      final ticket = EventTicket.fromJson(json);
      expect(ticket.qrCodeToken, 'TKT-2026-X8Y9Z0');
      expect(ticket.status, TicketStatus.valid);
    });
  });
}
