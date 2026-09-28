import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';

/// Student My Enrolled Programs Screen — backed by the `enrollments` table.
class StudentMyProgramsScreen extends StatefulWidget {
  const StudentMyProgramsScreen({super.key});

  @override
  State<StudentMyProgramsScreen> createState() =>
      _StudentMyProgramsScreenState();
}

class _StudentMyProgramsScreenState extends State<StudentMyProgramsScreen> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _myPrograms = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id;
      if (userId == null) throw Exception('Please sign in to view programs.');
      final rows = await client
          .from('enrollments')
          .select('id, status, progress_percent, programs(id, title, mentor_name, meeting_schedule)')
          .eq('student_id', userId)
          .order('created_at', ascending: false);
      final list = (rows as List).map((r) {
        final m = r as Map<String, dynamic>;
        final prog = (m['programs'] as Map<String, dynamic>?) ?? {};
        return {
          'id': prog['id'] ?? m['id'],
          'title': prog['title'] ?? 'Program',
          'mentorName': prog['mentor_name'] ?? 'Mentor',
          'meetingSchedule': prog['meeting_schedule'],
          'status': m['status'] ?? 'active',
          'progressPercent': ((m['progress_percent'] as num?)?.toDouble() ?? 0) / 100,
        };
      }).toList();
      if (!mounted) return;
      setState(() {
        _myPrograms = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: ECEmptyState(
            title: 'Something went wrong',
            message: _error!,
            icon: Icons.error_outline_rounded,
            actionLabel: 'Retry',
            onAction: _load,
          ),
        ),
      );
    }

    return Scaffold(
      body: _myPrograms.isEmpty
          ? ECEmptyState(
              title: 'No Enrolled Programs',
              message: 'Browse verified Christian mentors and join a structured discipleship cohort.',
              actionLabel: 'Explore Mentors & Cohorts',
              onAction: () => context.go(RouteNames.studentMentors),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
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
                                onPressed: () => context.go(
                                  '/student/learning/${item['id']}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
