import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/events/providers/event_provider.dart';
import 'package:go_router/go_router.dart';

class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(userEventTicketsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Digital Event Passes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/events'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Digital Event Passes', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Show the QR Code token to staff at venue entry for instant check-in.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),

                ticketsAsync.when(
                  data: (tickets) {
                    if (tickets.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const Icon(Icons.confirmation_number, size: 64, color: AppTheme.textMuted),
                              const SizedBox(height: 16),
                              const Text('You do not have any event tickets reserved.'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => context.go('/events'),
                                child: const Text('Browse Upcoming Events'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: tickets.length,
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];
                        final isUsed = ticket.status.name == 'used';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 20),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Row(
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                                  child: Center(
                                    child: Icon(Icons.qr_code_2, size: 80, color: isUsed ? Colors.grey : Colors.black),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Chip(
                                        backgroundColor: isUsed ? AppTheme.errorRed.withOpacity(0.2) : AppTheme.successGreen.withOpacity(0.2),
                                        label: Text(
                                          isUsed ? 'CHECKED IN (USED)' : 'VALID PASS',
                                          style: TextStyle(color: isUsed ? AppTheme.errorRed : AppTheme.successGreen, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(ticket.event?.title ?? 'Kingdom Event', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('Pass Token: ${ticket.qrCodeToken}', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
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
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading tickets: $err')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
