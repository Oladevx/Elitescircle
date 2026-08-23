import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';

class MentorCohortsScreen extends StatefulWidget {
  const MentorCohortsScreen({super.key});

  @override
  State<MentorCohortsScreen> createState() => _MentorCohortsScreenState();
}

class _MentorCohortsScreenState extends State<MentorCohortsScreen> {
  final List<Map<String, dynamic>> _cohorts = [];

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
                      onPressed: () => context.go(RouteNames.mentorPrograms),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_cohorts.isEmpty)
                  ECEmptyState(
                    title: 'No Cohorts Scheduled Yet',
                    message:
                        'Create your first discipleship cohort schedule to start gathering and shepherding believers.',
                    actionLabel: '+ Create First Cohort',
                    onAction: () => context.go(RouteNames.mentorPrograms),
                  )
                else
                  ..._cohorts.map((c) => const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
