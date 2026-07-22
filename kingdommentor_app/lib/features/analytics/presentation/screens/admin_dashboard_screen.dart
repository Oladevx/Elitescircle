import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/analytics/providers/analytics_provider.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(adminPlatformAnalyticsProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Admin Control Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Mentor Verification Queue',
            onPressed: () => context.go('/admin/queue'),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('KingdomMentor Financial & Ops Audit', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                        const SizedBox(height: 4),
                        Text('Global Gross Revenue, Platform Fee Retained (10%), and Operational Queues.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGold, foregroundColor: Colors.black),
                      onPressed: () async {
                        try {
                          final repo = ref.read(analyticsRepositoryProvider);
                          final res = await repo.exportFinancialCsv();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Financial CSV Report Downloaded: ${res["filename"]}'), backgroundColor: AppTheme.successGreen),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Export error: $e'), backgroundColor: AppTheme.errorRed),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Export Financial CSV'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                analyticsAsync.when(
                  data: (analytics) {
                    return Column(
                      children: [
                        // Revenue KPI Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Total Gross GMV',
                                value: '\$${analytics.totalGrossRevenue.toStringAsFixed(2)}',
                                icon: Icons.payments,
                                color: AppTheme.primaryGold,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Platform Net Fee (10%)',
                                value: '\$${analytics.totalPlatformFeeRetained.toStringAsFixed(2)}',
                                icon: Icons.account_balance,
                                color: AppTheme.successGreen,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Mentor Payouts (90%)',
                                value: '\$${analytics.totalMentorPayoutsReserved.toStringAsFixed(2)}',
                                icon: Icons.savings,
                                color: AppTheme.accentPurple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Platform Users Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Registered Disciples',
                                value: '${analytics.totalRegisteredUsers}',
                                icon: Icons.people,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Verified Mentors',
                                value: '${analytics.totalVerifiedMentors}',
                                icon: Icons.verified,
                                color: AppTheme.primaryGold,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Active Cohorts',
                                value: '${analytics.totalActiveCohorts}',
                                icon: Icons.class_,
                                color: AppTheme.warningAmber,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Quick Admin Action Shortcuts
                        Text('Operational Control Queues', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                child: ListTile(
                                  leading: const Icon(Icons.verified_user, color: AppTheme.primaryGold),
                                  title: const Text('Mentor Verification Queue'),
                                  subtitle: const Text('Approve or reject mentor applications'),
                                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                                  onTap: () => context.go('/admin/queue'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading platform metrics: $err')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({required String title, required String value, required IconData icon, required Color color}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
