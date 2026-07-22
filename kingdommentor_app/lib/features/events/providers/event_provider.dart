import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/events/models/kingdom_event.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket_tier.dart';
import 'package:kingdommentor_app/features/events/models/event_ticket.dart';
import 'package:kingdommentor_app/features/events/repositories/event_repository.dart';

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepository(ref.watch(supabaseClientProvider));
});

final upcomingEventsProvider = FutureProvider<List<KingdomEvent>>((ref) async {
  return ref.watch(eventRepositoryProvider).fetchUpcomingEvents();
});

final eventTicketTiersProvider = FutureProvider.family<List<EventTicketTier>, String>((ref, eventId) async {
  return ref.watch(eventRepositoryProvider).fetchEventTiers(eventId);
});

final userEventTicketsProvider = FutureProvider<List<EventTicket>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(eventRepositoryProvider).fetchUserTickets(user.id);
});
