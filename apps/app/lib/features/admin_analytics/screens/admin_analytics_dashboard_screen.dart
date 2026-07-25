import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/admin_analytics/models/platform_analytics_summary.dart';
import 'package:kingdom_mentor_app/features/admin_analytics/repositories/admin_analytics_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';

final platformAnalyticsProvider = FutureProvider<PlatformAnalyticsSummary>((ref) async {
  final repo = AdminAnalyticsRepository();
  return repo.fetchPlatformAnalytics();
});

class AdminAnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AdminAnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AdminAnalyticsDashboardScreen> createState() =>
      _AdminAnalyticsDashboardScreenState();
}

class _AdminAnalyticsDashboardScreenState
    extends ConsumerState<AdminAnalyticsDashboardScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshPlatformRollup() async {
    setState(() => _isRefreshing = true);

    try {
      final repo = AdminAnalyticsRepository();
      await repo.triggerPlatformRollup();
      ref.invalidate(platformAnalyticsProvider);

      if (mounted) {
        ECSnackbar.show(
          context,
          message: '⚡ System-Wide Platform Daily Rollup re-computed successfully!',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Platform rollup failed: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(platformAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Health & Executive Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshPlatformRollup,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.admin_panel_settings_rounded, size: 28, color: Colors.blue),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'System-Wide Operator Metrics',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Global financial volume, 10% platform fee net earnings, user growth, and KYC queue throughput.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),

            analyticsAsync.when(
              data: (summary) {
                return Column(
                  children: [
                    // Rollup Date Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded, size: 18, color: Colors.blue),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Platform Rollup Date: ${summary.rollupDate} (Growth: +${summary.growthRatePercent}% MoM)',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Grid KPI Cards
                    GridView.count(
                      crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildKpiCard(
                          context,
                          title: 'Gross Platform GMV',
                          value: summary.formattedGrossRevenue,
                          icon: Icons.account_balance_rounded,
                          color: Colors.green.shade800,
                          subtitle: 'Total volume processed',
                        ),
                        _buildKpiCard(
                          context,
                          title: 'Platform Net Fees (10%)',
                          value: summary.formattedNetFee,
                          icon: Icons.savings_rounded,
                          color: Colors.purple,
                          subtitle: 'Platform net cut',
                        ),
                        _buildKpiCard(
                          context,
                          title: 'Total Platform Users',
                          value: summary.totalUsers.toString(),
                          icon: Icons.people_alt_rounded,
                          color: Colors.blue,
                          subtitle: '${summary.totalMentors} Mentors / ${summary.totalStudents} Students',
                        ),
                        _buildKpiCard(
                          context,
                          title: 'KYC Queue Status',
                          value: '${summary.verificationQueuePending} Pending',
                          icon: Icons.badge_rounded,
                          color: summary.verificationQueuePending > 0 ? Colors.orange : Colors.green,
                          subtitle: '${summary.verificationThroughputApproved} Verified Mentors',
                        ),
                      ],
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading platform analytics: $err'),
            ),
            const SizedBox(height: AppSpacing.xl),

            ECButton(
              label: 'Re-Run System-Wide Daily Rollup',
              isLoading: _isRefreshing,
              onPressed: _refreshPlatformRollup,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
