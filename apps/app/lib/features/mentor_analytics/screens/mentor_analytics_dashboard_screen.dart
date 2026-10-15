import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/mentor_analytics/models/mentor_analytics_summary.dart';
import 'package:elites_circle_app/features/mentor_analytics/repositories/mentor_analytics_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

final mentorAnalyticsProvider = FutureProvider<MentorAnalyticsSummary>((ref) async {
  final repo = MentorAnalyticsRepository();
  return repo.fetchMentorAnalytics();
});

class MentorAnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const MentorAnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<MentorAnalyticsDashboardScreen> createState() =>
      _MentorAnalyticsDashboardScreenState();
}

class _MentorAnalyticsDashboardScreenState
    extends ConsumerState<MentorAnalyticsDashboardScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshRollup() async {
    setState(() => _isRefreshing = true);

    try {
      final repo = MentorAnalyticsRepository();
      await repo.triggerRollupRefresh();
      ref.invalidate(mentorAnalyticsProvider);

      if (mounted) {
        ECSnackbar.show(
          context,
          message: '⚡ Daily Analytics Rollup re-computed successfully!',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Rollup computation failed: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(mentorAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentor Performance Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshRollup,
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
                const Icon(Icons.insights_rounded, size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Program & Revenue Intelligence',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Pre-computed daily rollups for revenue, cohort completion, community engagement, and attendance.',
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
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: Colors.purple.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.history_toggle_off_rounded, size: 18, color: Colors.purple),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Pre-computed Rollup Snapshot: ${summary.rollupDate} (Daily Batch Engine)',
                              style: const TextStyle(
                                color: Colors.purple,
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
                          title: 'Net Revenue',
                          value: summary.formattedRevenue,
                          icon: Icons.payments_rounded,
                          color: Colors.green,
                          subtitle: 'Digital store & cohort fees',
                        ),
                        _buildKpiCard(
                          context,
                          title: 'Active Students',
                          value: summary.activeEnrollments.toString(),
                          icon: Icons.groups_rounded,
                          color: Colors.blue,
                          subtitle: 'Enrolled in active cohorts',
                        ),
                        _buildKpiCard(
                          context,
                          title: 'Completion Rate',
                          value: '${summary.completionRatePercent}%',
                          icon: Icons.school_rounded,
                          color: Colors.purple,
                          subtitle: 'Graduated participants',
                        ),
                        _buildKpiCard(
                          context,
                          title: 'Live Attendance',
                          value: '${summary.attendanceRatePercent}%',
                          icon: Icons.headset_mic_rounded,
                          color: Colors.orange,
                          subtitle: 'Voice rooms & 1-on-1 consultations',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Community Engagement Activity Card
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.purple,
                              child: Icon(Icons.forum_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Cohort Community Engagement', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    '${summary.engagementPostsCount} discussion posts, announcements, and peer responses logged in feed.',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading analytics: $err'),
            ),
            const SizedBox(height: AppSpacing.xl),

            ECButton(
              label: 'Re-Run Analytics Daily Rollup',
              isLoading: _isRefreshing,
              onPressed: _refreshRollup,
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
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
