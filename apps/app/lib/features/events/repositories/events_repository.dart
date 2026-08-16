import 'package:elites_circle_app/features/events/models/event_item.dart';
import 'package:elites_circle_app/features/events/models/event_ticket.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EventsRepository {
  EventsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<EventItem>> fetchEvents() async {
    final eventsRes = await _client.from('events').select('*, tiers:ticket_tiers(*)').order('start_time', ascending: true);
    return (eventsRes as List).map((json) => EventItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<EventTicket>> fetchMyTickets() async {
    final user = _client.auth.currentUser;
    final buyerId = user!.id;

    try {
      final ticketsRes = await _client.from('tickets').select('*').eq('buyer_id', buyerId).order('created_at', ascending: false);
      return (ticketsRes as List).map((json) => EventTicket.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<EventTicket> purchaseTicket(String tierId) async {
    final user = _client.auth.currentUser;
    final buyerId = user!.id;

    // Execute atomic capacity-enforced RPC
    final response = await _client.rpc('purchase_ticket_atomic', params: {
      'p_tier_id': tierId,
      'p_buyer_id': buyerId,
    });

    return EventTicket.fromJson(response as Map<String, dynamic>);
  }

  Future<void> checkInTicket(String ticketCode) async {
    try {
      await _client.from('tickets').update({
        'status': 'checked_in',
        'checked_in_at': DateTime.now().toIso8601String(),
      }).eq('ticket_code', ticketCode);
    } catch (_) {}
  }

  Future<void> cancelEvent(String eventId) async {
    await _client.from('events').update({'status': 'cancelled'}).eq('id', eventId);
    // Bulk refund Loop 17 logic across sold tickets
    await _client.from('tickets').update({'status': 'refunded'}).eq('event_id', eventId);
  }
}
