import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/payments/providers/payment_provider.dart';
import 'package:go_router/go_router.dart';

class MentorEarningsScreen extends ConsumerWidget {
  const MentorEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(mentorEarningsProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financials & Mentor Earnings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: earningsAsync.when(
        data: (summary) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revenue Breakdown & Payouts',
                      style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'KingdomMentor automatically reserves a 10% platform fee for infrastructure, payment routing, and global server hosting.',
                      style: GoogleFonts.inter(color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 24),

                    // Metrics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: isDesktop ? 3 : 1,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isDesktop ? 1.6 : 2.2,
                      children: [
                        _buildMetricCard(
                          'Total Gross Revenue',
                          '\$${summary.totalRevenue.toStringAsFixed(2)}',
                          Icons.account_balance_wallet,
                          AppTheme.primaryGold,
                        ),
                        _buildMetricCard(
                          'Platform Fee Cut (10%)',
                          '\$${summary.platformFee.toStringAsFixed(2)}',
                          Icons.pie_chart_outline,
                          AppTheme.textMuted,
                        ),
                        _buildMetricCard(
                          'Net Mentor Earnings (90%)',
                          '\$${summary.netEarnings.toStringAsFixed(2)}',
                          Icons.verified,
                          AppTheme.successGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Available for Bank Payout', style: GoogleFonts.outfit(fontSize: 16, color: AppTheme.textMuted)),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${summary.availableForPayout.toStringAsFixed(2)}',
                                  style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.successGreen),
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: summary.availableForPayout > 0 ? () {} : null,
                              icon: const Icon(Icons.send),
                              label: const Text('Request Payout Release'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading financial summary: $err')),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color accentColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                Icon(icon, color: accentColor, size: 22),
              ],
            ),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
          ],
        ),
      ),
    );
  }
}
