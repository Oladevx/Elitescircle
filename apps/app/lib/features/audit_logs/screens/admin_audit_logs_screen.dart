import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/audit_logs/models/audit_log_entry.dart';
import 'package:elites_circle_app/features/audit_logs/repositories/audit_logs_repository.dart';

final selectedAuditFilterProvider = StateProvider<String>((ref) => 'ALL');

final auditLogsProvider = FutureProvider<List<AuditLogEntry>>((ref) async {
  final filter = ref.watch(selectedAuditFilterProvider);
  final repo = AuditLogsRepository();
  return repo.fetchAuditLogs(filterAction: filter);
});

class AdminAuditLogsScreen extends ConsumerWidget {
  const AdminAuditLogsScreen({super.key});

  void _showMetadataInspector(BuildContext context, AuditLogEntry entry) {
    final jsonString =
        const JsonEncoder.withIndent('  ').convert(entry.metadata);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Audit Metadata: ${entry.action}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  'Actor ID: ${entry.actorId} (${entry.actorRole.toUpperCase()})'),
              Text('Target Type: ${entry.targetType} [${entry.targetId}]'),
              Text('IP Address: ${entry.ipAddress}'),
              Text('Timestamp: ${entry.createdAt.toIso8601String()}'),
              const SizedBox(height: 12),
              const Text('Payload Metadata:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: SelectableText(
                  jsonString,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.greenAccent,
                      fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(auditLogsProvider);
    final currentFilter = ref.watch(selectedAuditFilterProvider);

    final filters = [
      'ALL',
      'KYC',
      'PAYOUT',
      'REFUND',
      'MODERATION',
      'DEANONYMIZE'
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Log Consolidation Viewer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(auditLogsProvider),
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
                const Icon(Icons.security_rounded,
                    size: 28, color: Colors.redAccent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Sensitive Platform Audit Trail',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
                'Captures sensitive actions from Loops 9, 15, 17, 26, & 27: "Who did what, when".'),
            const SizedBox(height: AppSpacing.lg),

            // Category Filter Chips
            Wrap(
              spacing: 8,
              children: filters.map((f) {
                final isSelected = currentFilter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(selectedAuditFilterProvider.notifier).state = f;
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            logsAsync.when(
              data: (logs) {
                if (logs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No audit logs matching selected filter.'),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    final isDanger = log.action.contains('DEANONYMIZE') ||
                        log.action.contains('REFUND');

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: isDanger
                              ? Colors.red.shade300
                              : Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.5),
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isDanger
                              ? Colors.red.shade100
                              : Colors.blue.shade100,
                          child: Icon(
                            isDanger
                                ? Icons.warning_rounded
                                : Icons.receipt_long_rounded,
                            color: isDanger ? Colors.red : Colors.blue,
                            size: 20,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              log.action,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                log.actorRole.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          'Actor: ${log.actorId} • Target: ${log.targetType} [${log.targetId}]\nTimestamp: ${log.createdAt.toIso8601String().replaceAll("T", " ").substring(0, 19)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.code_rounded, size: 20),
                          tooltip: 'Inspect Metadata JSON',
                          onPressed: () => _showMetadataInspector(context, log),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading audit logs: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
