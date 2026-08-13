import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/events/models/event_item.dart';
import 'package:elites_circle_app/features/events/models/event_ticket.dart';
import 'package:elites_circle_app/features/events/repositories/events_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

final eventsListProvider = FutureProvider<List<EventItem>>((ref) async {
  final repo = EventsRepository();
  return repo.fetchEvents();
});

final myTicketsProvider = FutureProvider<List<EventTicket>>((ref) async {
  final repo = EventsRepository();
  return repo.fetchMyTickets();
});

class EventsListScreen extends ConsumerStatefulWidget {
  const EventsListScreen({super.key});

  @override
  ConsumerState<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends ConsumerState<EventsListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _checkinCodeController = TextEditingController();
  bool _isPurchasing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _checkinCodeController.dispose();
    super.dispose();
  }

  Future<void> _purchaseTicket(EventTier tier) async {
    if (tier.isSoldOut) {
      ECSnackbar.show(context,
          message: 'This ticket tier is completely sold out.',
          type: ECSnackbarType.error);
      return;
    }

    setState(() => _isPurchasing = true);

    try {
      final repo = EventsRepository();
      final ticket = await repo.purchaseTicket(tier.id);

      ref.invalidate(eventsListProvider);
      ref.invalidate(myTicketsProvider);

      if (mounted) {
        ECSnackbar.show(
          context,
          message:
              '🎟️ Pass issued! Code: ${ticket.ticketCode}. View pass in My Tickets tab.',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: e.toString().replaceAll('Exception: ', ''),
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }

  Future<void> _checkInTicket() async {
    final code = _checkinCodeController.text.trim();
    if (code.isEmpty) return;

    try {
      final repo = EventsRepository();
      await repo.checkInTicket(code);
      _checkinCodeController.clear();
      ref.invalidate(myTicketsProvider);

      if (mounted) {
        ECSnackbar.show(context,
            message: '✅ Ticket check-in successful for $code!');
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Check-in failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  Future<void> _cancelEvent(EventItem event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel ${event.title}?'),
        content: const Text(
          '⚠️ Cancelling an event will automatically trigger a BULK REFUND (Loop 17 core) across all issued tickets. This action cannot be undone. Proceed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Event'),
          ),
          ECButton(
            label: 'Cancel & Bulk Refund',
            variant: ECButtonVariant.danger,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = EventsRepository();
      await repo.cancelEvent(event.id);
      ref.invalidate(eventsListProvider);
      ref.invalidate(myTicketsProvider);

      if (mounted) {
        ECSnackbar.show(
          context,
          message:
              'Event cancelled. Bulk refund initiated across all issued tickets.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsListProvider);
    final ticketsAsync = ref.watch(myTicketsProvider);
    final authState = ref.watch(authStateNotifierProvider);
    final isMentorOrAdmin = (authState is Authenticated) &&
        (authState.role == 'mentor' || authState.role == 'admin');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conferences & Event Ticketing'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            const Tab(
                text: 'Events Catalog', icon: Icon(Icons.event_seat_rounded)),
            const Tab(
                text: 'My Ticket Passes',
                icon: Icon(Icons.confirmation_number_rounded)),
            if (isMentorOrAdmin)
              const Tab(
                  text: 'Organizer Check-in',
                  icon: Icon(Icons.qr_code_scanner_rounded)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Events Catalog
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_note_rounded,
                        size: 28, color: Colors.orange),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Upcoming Retreats & Summits',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                    'Multi-tier capacity ticketing with row-level locking concurrency protection.'),
                const SizedBox(height: AppSpacing.lg),
                eventsAsync.when(
                  data: (events) {
                    if (events.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Text('No upcoming events scheduled.'),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: events.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.lg),
                      itemBuilder: (context, index) {
                        final e = events[index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            side: BorderSide(
                              color: e.isCancelled
                                  ? Colors.red.shade400
                                  : Theme.of(context)
                                      .colorScheme
                                      .outlineVariant
                                      .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (e.isCancelled)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(
                                        bottom: AppSpacing.md),
                                    padding: const EdgeInsets.all(8),
                                    color: Colors.red.shade100,
                                    child: const Text(
                                      '🚫 EVENT CANCELLED — BULK REFUNDS PROCESSED',
                                      style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11),
                                    ),
                                  ),
                                Text(
                                  e.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(e.location),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(e.description),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Available Ticket Tiers',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                ...e.tiers.map((tier) {
                                  return Container(
                                    margin: const EdgeInsets.only(
                                        bottom: AppSpacing.sm),
                                    padding:
                                        const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.3),
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.sm),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tier.tierName,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              Text(
                                                tier.isSoldOut
                                                    ? '🔴 SOLD OUT (${tier.totalCapacity}/${tier.totalCapacity})'
                                                    : '🟢 ${tier.remainingCapacity} seats left (${tier.ticketsSold}/${tier.totalCapacity} sold)',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tier.isSoldOut
                                                      ? Colors.red
                                                      : Colors.green.shade800,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          tier.formattedPrice,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        ElevatedButton(
                                          onPressed: (!tier.isSoldOut &&
                                                  !e.isCancelled &&
                                                  !_isPurchasing)
                                              ? () => _purchaseTicket(tier)
                                              : null,
                                          child: const Text('Get Ticket'),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                if (isMentorOrAdmin && !e.isCancelled) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => _cancelEvent(e),
                                      icon: const Icon(Icons.cancel,
                                          color: Colors.red, size: 16),
                                      label: const Text(
                                          'Cancel Event & Refund All',
                                          style: TextStyle(color: Colors.red)),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading events: $err'),
                ),
              ],
            ),
          ),

          // Tab 2: My Purchased Tickets
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.qr_code_2_rounded,
                        size: 28, color: Colors.purple),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'My Event Digital Passes',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                    'Present QR Pass or Ticket Code at check-in desk for entry.'),
                const SizedBox(height: AppSpacing.lg),
                ticketsAsync.when(
                  data: (tickets) {
                    if (tickets.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Text('No event tickets issued.'),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: tickets.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final t = tickets[index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            side: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.qr_code_rounded,
                                          size: 48),
                                      const SizedBox(width: AppSpacing.md),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('DIGITAL ENTRY PASS',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold)),
                                          Text(t.ticketCode,
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold)),
                                          Text(
                                              'Status: ${t.status.toUpperCase()}',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: t.isCheckedIn
                                                      ? Colors.green
                                                      : Colors.purple,
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading tickets: $err'),
                ),
              ],
            ),
          ),

          // Tab 3: Organizer Check-In Portal
          if (isMentorOrAdmin)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Organizer Check-in Portal',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                      'Enter or scan attendee ticket code to record entry.'),
                  const SizedBox(height: AppSpacing.lg),
                  ECTextField(
                    controller: _checkinCodeController,
                    label: 'Ticket Code',
                    hint: 'EC-EVT-EVT101-VIP99',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECButton(
                    label: 'Confirm Attendee Check-In',
                    onPressed: _checkInTicket,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
