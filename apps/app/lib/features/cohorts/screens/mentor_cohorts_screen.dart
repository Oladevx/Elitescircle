import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

class MentorCohortsScreen extends StatefulWidget {
  const MentorCohortsScreen({super.key});

  @override
  State<MentorCohortsScreen> createState() => _MentorCohortsScreenState();
}

class _MentorCohortsScreenState extends State<MentorCohortsScreen> {
  List<Map<String, dynamic>> _cohorts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final rows = await Supabase.instance.client
          .from('cohorts')
          .select('*')
          .order('created_at', ascending: false)
          .limit(100);
      if (!mounted) return;
      setState(() {
        _cohorts = (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget listBody;
    if (_isLoading) {
      listBody = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      listBody = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Error loading cohorts: $_error'),
          const SizedBox(height: 12),
          ECButton(label: 'Retry', onPressed: _load),
        ]),
      );
    } else if (_cohorts.isEmpty) {
      listBody = ECEmptyState(
        title: 'No Cohorts Scheduled Yet',
        message:
            'Create your first discipleship cohort schedule to start gathering and shepherding believers.',
        actionLabel: '+ Create First Cohort',
        onAction: () => context.go(RouteNames.mentorPrograms),
      );
    } else {
      listBody = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _cohorts.length,
          itemBuilder: (context, i) {
            final c = _cohorts[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ECCard(
                title: (c['title'] ?? c['name'] ?? 'Cohort') as String,
                subtitle: '${c['status'] ?? 'scheduled'} • ${c['created_at'] ?? ''}',
                child: Text(
                  'Capacity: ${c['capacity'] ?? c['max_students'] ?? '—'} • Enrolled: ${c['enrolled_count'] ?? 0}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cohort Scheduling & Management'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
        ],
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
                                ?.copyWith(fontWeight: FontWeight.bold),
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
                listBody,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
