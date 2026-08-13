import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/moderation/models/community_report.dart';
import 'package:elites_circle_app/features/moderation/repositories/moderation_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

final adminReportQueueProvider =
    FutureProvider<List<CommunityReport>>((ref) async {
  final repo = ModerationRepository();
  return repo.fetchAdminReportQueue();
});

class AdminReportQueueScreen extends ConsumerStatefulWidget {
  const AdminReportQueueScreen({super.key});

  @override
  ConsumerState<AdminReportQueueScreen> createState() =>
      _AdminReportQueueScreenState();
}

class _AdminReportQueueScreenState
    extends ConsumerState<AdminReportQueueScreen> {
  Future<void> _handleResolve(
      String reportId, String status, String actionLabel) async {
    try {
      final repo = ModerationRepository();
      await repo.resolveReport(
          reportId: reportId, status: status, notes: actionLabel);
      ref.invalidate(adminReportQueueProvider);
      if (mounted) {
        ECSnackbar.show(context, message: 'Report $status ($actionLabel)');
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Error resolving report: $e', type: ECSnackbarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final queueAsync = ref.watch(adminReportQueueProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Community Moderation Queue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(adminReportQueueProvider),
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
                const Icon(Icons.admin_panel_settings_rounded,
                    size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Flagged Content Queue',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Review reported community discussions and comments requiring administrative moderation.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            queueAsync.when(
              data: (reports) {
                if (reports.isEmpty) {
                  return Card(
                    elevation: 0,
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.xxl),
                      child: Center(
                        child: Text(
                            '🎉 Moderation Queue is empty! No flagged reports.'),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: reports.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final rep = reports[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Colors.red.shade200,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    rep.targetType.toUpperCase(),
                                    style: TextStyle(
                                      color: Colors.red.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Reported by ${rep.reporterName}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const Spacer(),
                                Text(
                                  '${rep.createdAt.hour}:${rep.createdAt.minute.toString().padLeft(2, '0')}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),

                            Text(
                              'Reason:',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red.shade900,
                                  ),
                            ),
                            Text(rep.reason),
                            const SizedBox(height: AppSpacing.md),

                            if (rep.targetSnippet != null) ...[
                              Text(
                                'Content Snippet:',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.4),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: Text(
                                  rep.targetSnippet!,
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],

                            // Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ECButton(
                                  label: 'Dismiss Report',
                                  variant: ECButtonVariant.ghost,
                                  onPressed: () => _handleResolve(rep.id,
                                      'dismissed', 'Dismissed by Admin'),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                ECButton(
                                  label: 'Delete Content & Resolve',
                                  variant: ECButtonVariant.danger,
                                  onPressed: () => _handleResolve(rep.id,
                                      'resolved', 'Content deleted & resolved'),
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
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading queue: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
