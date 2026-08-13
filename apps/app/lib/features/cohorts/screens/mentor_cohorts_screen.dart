import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

class MentorCohortsScreen extends StatelessWidget {
  const MentorCohortsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cohort Scheduling & Management'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Cohort Schedules',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                              'Manage group capacity, weekly live session recurring schedules, and co-facilitators.'),
                        ],
                      ),
                    ),
                    ECButton(
                      label: 'Schedule New Cohort',
                      icon: Icons.add,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Opening new cohort schedule wizard...')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                  'Christian Leadership Fall 2026 Cohort',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(4)),
                              child: const Text('ACTIVE (20/25 Enrolled)',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                            'Schedule: Every Tuesday at 4:00 PM EST via Jitsi Meet'),
                        const SizedBox(height: 4),
                        const Text('Co-Facilitators: Pastor Marcus Vance'),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            ECButton(
                              label: 'Manage Enrolled Students',
                              size: ECButtonSize.small,
                              variant: ECButtonVariant.secondary,
                              onPressed: () =>
                                  context.go(RouteNames.mentorStudents),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            ECButton(
                              label: 'Join Live Room',
                              size: ECButtonSize.small,
                              onPressed: () =>
                                  context.go(RouteNames.mentorLiveSessions),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
