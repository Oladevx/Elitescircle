import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/programs/screens/program_editor_screen.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_empty_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';

/// Mentor Program Management List Screen (Loop 10)
class MentorProgramsListScreen extends ConsumerStatefulWidget {
  const MentorProgramsListScreen({super.key});

  @override
  ConsumerState<MentorProgramsListScreen> createState() =>
      _MentorProgramsListScreenState();
}

class _MentorProgramsListScreenState
    extends ConsumerState<MentorProgramsListScreen> {
  final List<Map<String, dynamic>> _programs = [
    {
      'id': 'p1',
      'title': 'Kingdom Leadership & Ministry Foundations',
      'description': '12-week intensive cohort for emerging pastors and ministry team leaders.',
      'type': 'cohort',
      'priceCents': 15000,
      'currency': 'USD',
      'status': 'published',
      'maxStudents': 25,
      'enrolledCount': 18,
    },
    {
      'id': 'p2',
      'title': 'Personal Discipleship & Biblical Ethics',
      'description': 'Self-paced video & workbook curriculum on daily spiritual disciplines.',
      'type': 'self_paced',
      'priceCents': 0,
      'currency': 'USD',
      'status': 'published',
      'maxStudents': null,
      'enrolledCount': 42,
    },
    {
      'id': 'p3',
      'title': '1-on-1 Pastoral Mentorship & Coaching',
      'description': 'Direct monthly consultation and spiritual direction sessions.',
      'type': 'one_on_one',
      'priceCents': 25000,
      'currency': 'USD',
      'status': 'draft',
      'maxStudents': 5,
      'enrolledCount': 0,
    },
  ];

  void _publishProgram(Map<String, dynamic> program) {
    setState(() {
      program['status'] = 'published';
    });
    KMSnackbar.show(
      context,
      message: 'Program "${program['title']}" published successfully!',
      type: KMSnackbarType.success,
    );
  }

  void _archiveProgram(Map<String, dynamic> program) {
    final activeCount = program['enrolledCount'] as int;
    if (activeCount > 0 && program['status'] == 'published') {
      KMModal.show<void>(
        context: context,
        title: 'Active Enrollments Protection',
        child: Text(
          'Cannot archive "${program['title']}" while $activeCount students are actively enrolled. Please close enrollment first.',
        ),
        actions: [
          KMButton(
            label: 'Close Enrollment First',
            variant: KMButtonVariant.secondary,
            onPressed: () {
              setState(() {
                program['status'] = 'closed';
              });
              Navigator.of(context).pop();
              KMSnackbar.show(context, message: 'Enrollment closed.');
            },
          ),
          KMButton(
            label: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
      return;
    }

    setState(() {
      program['status'] = 'archived';
    });
    KMSnackbar.show(
      context,
      message: 'Program archived.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Program Management'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: KMButton(
              label: 'Create Program',
              icon: Icons.add_rounded,
              size: KMButtonSize.small,
              onPressed: () async {
                final result = await Navigator.of(context).push<Map<String, dynamic>>(
                  MaterialPageRoute(
                    builder: (context) => const ProgramEditorScreen(),
                  ),
                );
                if (result != null) {
                  setState(() => _programs.insert(0, result));
                }
              },
            ),
          ),
        ],
      ),
      body: _programs.isEmpty
          ? KMEmptyState(
              title: 'No Programs Created',
              message: 'Start by creating your first mentorship program listing.',
              actionLabel: 'Create Program',
              onAction: () async {
                final result = await Navigator.of(context).push<Map<String, dynamic>>(
                  MaterialPageRoute(
                    builder: (context) => const ProgramEditorScreen(),
                  ),
                );
                if (result != null) {
                  setState(() => _programs.insert(0, result));
                }
              },
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _programs.length,
              itemBuilder: (context, index) {
                final item = _programs[index];
                final priceCents = item['priceCents'] as int;
                final priceStr = priceCents == 0
                    ? 'FREE'
                    : '\$${(priceCents / 100).toStringAsFixed(2)} USD';

                KMBadgeVariant badgeVariant;
                switch (item['status']) {
                  case 'published':
                    badgeVariant = KMBadgeVariant.success;
                  case 'full':
                    badgeVariant = KMBadgeVariant.warning;
                  case 'closed':
                    badgeVariant = KMBadgeVariant.error;
                  case 'archived':
                    badgeVariant = KMBadgeVariant.outline;
                  case 'draft':
                  default:
                    badgeVariant = KMBadgeVariant.primary;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: KMCard(
                    title: item['title'] as String,
                    subtitle: '${(item['type'] as String).replaceAll('_', ' ').toUpperCase()} • $priceStr',
                    action: KMBadge(
                      label: (item['status'] as String).toUpperCase(),
                      variant: badgeVariant,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['description'] as String,
                          style: theme.textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Icon(Icons.people_outline_rounded, size: 16, color: theme.colorScheme.primary),
                            const SizedBox(width: 4),
                            Text(
                              'Students: ${item['enrolledCount']}${item['maxStudents'] != null ? " / ${item['maxStudents']}" : ""}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (item['status'] == 'draft') ...[
                              KMButton(
                                label: 'Publish',
                                size: KMButtonSize.small,
                                onPressed: () => _publishProgram(item),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            KMButton(
                              label: 'Archive',
                              variant: KMButtonVariant.ghost,
                              size: KMButtonSize.small,
                              onPressed: () => _archiveProgram(item),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
