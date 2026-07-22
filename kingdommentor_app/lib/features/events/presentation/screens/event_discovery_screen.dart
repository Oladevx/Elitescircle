import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/shimmer_loading.dart';
import 'package:kingdommentor_app/features/events/models/kingdom_event.dart';
import 'package:kingdommentor_app/features/events/providers/event_provider.dart';
import 'package:go_router/go_router.dart';

class EventDiscoveryScreen extends ConsumerWidget {
  const EventDiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(upcomingEventsProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kingdom Conferences & Events'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: 'My Tickets Pass',
            onPressed: () => context.go('/events/tickets'),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Staff Check-in Scanner',
            onPressed: () => context.go('/events/scanner'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Upcoming Conferences & Gatherings', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Attend virtual prayer summits, prophetic masterclasses, and physical kingdom gatherings.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),

                eventsAsync.when(
                  data: (events) {
                    if (events.isEmpty) {
                      return RichEmptyState(
                        icon: Icons.event_available,
                        title: 'No Upcoming Events Yet',
                        subtitle: 'Kingdom conferences, prophetic summits, and virtual gatherings will appear here. Stay tuned!',
                        ctaLabel: 'View My Tickets',
                        onCta: () => context.go('/events/tickets'),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final isVirtual = event.eventFormat == EventFormat.virtual;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      backgroundColor: isVirtual ? AppTheme.surfaceNavy : AppTheme.successGreen.withOpacity(0.2),
                                      label: Text(
                                        event.eventFormat.displayName,
                                        style: TextStyle(
                                          color: isVirtual ? AppTheme.primaryGold : AppTheme.successGreen,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Date: ${event.startTime.toIso8601String().split("T")[0]}',
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(event.title, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                                const SizedBox(height: 6),
                                Text(event.description, style: const TextStyle(color: AppTheme.textMuted)),
                                const SizedBox(height: 12),
                                if (event.venueName != null) ...[
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on, color: AppTheme.primaryGold, size: 16),
                                      const SizedBox(width: 6),
                                      Text('${event.venueName} · ${event.venueAddress ?? ""}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ],
                                const Divider(height: 24, color: Colors.white10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Multi-Tier Passes Available', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        _showTierPurchaseModal(context, ref, event);
                                      },
                                      icon: const Icon(Icons.confirmation_number, size: 16),
                                      label: const Text('Get Event Pass'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => Column(
                    children: List.generate(3, (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ShimmerBox(height: 140, borderRadius: 16),
                    )),
                  ),
                  error: (err, _) => RichEmptyState(
                    icon: Icons.wifi_off,
                    iconColor: AppTheme.errorRed,
                    title: 'Could Not Load Events',
                    subtitle: 'Please check your connection and try again.',
                    ctaLabel: 'Retry',
                    onCta: () => ref.invalidate(upcomingEventsProvider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTierPurchaseModal(BuildContext context, WidgetRef ref, KingdomEvent event) {
    final tiersAsync = ref.read(eventTicketTiersProvider(event.id));

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardNavy,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Select Ticket Tier', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
            const SizedBox(height: 8),
            Text(event.title, style: const TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final repo = ref.read(eventRepositoryProvider);
                // Sample tier purchase
                final res = await repo.purchaseEventTicket('tier-id-placeholder', null);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  if (res['success'] == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ticket Issued! QR Token: ${res["qr_code_token"]}'), backgroundColor: AppTheme.successGreen),
                    );
                    context.go('/events/tickets');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res['error'] ?? 'Purchase failed'), backgroundColor: AppTheme.errorRed),
                    );
                  }
                }
              },
              child: const Text('Reserve General Pass (\$20.00)'),
            ),
          ],
        ),
      ),
    );
  }
}
