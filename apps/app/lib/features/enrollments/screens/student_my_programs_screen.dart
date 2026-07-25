import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_empty_state.dart';

/// Student My Enrolled Programs Screen (Loop 12)
class StudentMyProgramsScreen extends StatefulWidget {
  const StudentMyProgramsScreen({super.key});

  @override
  State<StudentMyProgramsScreen> createState() =>
      _StudentMyProgramsScreenState();
}

class _StudentMyProgramsScreenState extends State<StudentMyProgramsScreen> {
  final List<Map<String, dynamic>> _myPrograms = [
    {
      'id': 'p1',
      'title': 'Elites Leadership & Ministry Foundations',
      'mentorName': 'Pastor David Okon',
      'type': 'cohort',
      'status': 'active',
      'cohortName': 'Fall 2026 Cohort',
      'meetingSchedule': 'Mondays • 19:00 - 20:30 WAT',
      'progressPercent': 0.35,
    },
    {
      'id': 'p2',
      'title': 'Personal Discipleship & Biblical Ethics',
      'mentorName': 'Dr. Elizabeth Mensah',
      'type': 'self_paced',
      'status': 'active',
      'cohortName': null,
      'meetingSchedule': 'Self-paced downloads',
      'progressPercent': 0.70,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Enrolled Programs'),
      ),
      body: _myPrograms.isEmpty
          ? ECEmptyState(
              title: 'No Enrolled Programs',
              message: 'Browse verified mentors and enroll in a cohort or self-paced course.',
              actionLabel: 'Browse Mentors',
              onAction: () {},
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _myPrograms.length,
              itemBuilder: (context, index) {
                final item = _myPrograms[index];
                final progress = (item['progressPercent'] as double) * 100;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ECCard(
                    title: item['title'] as String,
                    subtitle: 'Mentor: ${item['mentorName']}',
                    action: const ECBadge(
                      label: 'ACTIVE',
                      variant: ECBadgeVariant.success,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item['meetingSchedule'] != null) ...[
                          Row(
                            children: [
                              Icon(Icons.event_rounded, size: 16, color: theme.colorScheme.primary),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                item['meetingSchedule'] as String,
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        Text(
                          'Course Progress: ${progress.toInt()}%',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: item['progressPercent'] as double,
                          borderRadius: BorderRadius.circular(4),
                          minHeight: 6,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ECButton(
                              label: 'Go to Classroom',
                              size: ECButtonSize.small,
                              onPressed: () => context.go('/student/ai-study'),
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
