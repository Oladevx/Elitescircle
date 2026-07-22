import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/events/models/kingdom_event.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket_tier.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket.dart';

class EventRepository {
  final SupabaseClient _supabase;

  EventRepository(this._supabase);

  // Fetch Published Events
  Future<List<KingdomEvent>> fetchUpcomingEvents() async {
    final response = await _supabase
        .from('kingdom_events')
        .select()
        .eq('is_published', true)
        .order('start_time', ascending: true);

    return (response as List<dynamic>)
        .map((e) => KingdomEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fetch Ticket Tiers for Event
  Future<List<EventTicketTier>> fetchEventTiers(String eventId) async {
    final response = await _supabase
        .from('event_ticket_tiers')
        .select()
        .eq('event_id', eventId);

    return (response as List<dynamic>)
        .map((e) => EventTicketTier.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Purchase Event Ticket Pass (Atomic RPC)
  Future<Map<String, dynamic>> purchaseEventTicket(String tierId, String? paymentTxId) async {
    final response = await _supabase.rpc('purchase_event_ticket', params: {
      'p_tier_id': tierId,
      'p_payment_tx_id': paymentTxId,
    });
    return response as Map<String, dynamic>;
  }

  // Validate & Check-in Ticket (Staff Scanner RPC)
  Future<Map<String, dynamic>> validateAndCheckinTicket(String qrCodeToken) async {
    final response = await _supabase.rpc('validate_and_checkin_ticket', params: {
      'p_qr_code': qrCodeToken,
    });
    return response as Map<String, dynamic>;
  }

  // Fetch User Tickets Pass List
  Future<List<EventTicket>> fetchUserTickets(String attendeeId) async {
    final response = await _supabase
        .from('event_tickets')
        .select('*, kingdom_events(*), event_ticket_tiers(*)')
        .eq('attendee_id', attendeeId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => EventTicket.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
