import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

class MentorCohortsScreen extends StatefulWidget {
  const MentorCohortsScreen({super.key});

  @override
  State<MentorCohortsScreen> createState() => _MentorCohortsScreenState();
}

class _MentorCohortsScreenState extends State<MentorCohortsScreen> {
  List<Map<String, dynamic>> _cohorts = [];
  List<Map<String, dynamic>> _programs = [];
  bool _isLoading = true;
  String? _error;

  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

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
      final mentorId = client.auth.currentUser?.id;

      // Load mentor's programs for the creation modal
      if (mentorId != null) {
        final progRows = await client
            .from('programs')
            .select('id, title')
            .eq('mentor_id', mentorId)
            .order('created_at', ascending: false);
        _programs = (progRows as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }

      List<Map<String, dynamic>> loadedCohorts = [];
      try {
        final rows = await client
            .from('cohort_schedules')
            .select('*, programs(title, mentor_id)')
            .order('created_at', ascending: false)
            .limit(100);
        loadedCohorts = (rows as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .where((row) {
              if (mentorId == null) return true;
              final prog = row['programs'] as Map?;
              return prog == null || prog['mentor_id'] == mentorId;
            })
            .toList();
      } catch (_) {
        final rows = await client
            .from('cohorts')
            .select('*')
            .order('created_at', ascending: false)
            .limit(100);
        loadedCohorts = (rows as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }

      if (!mounted) return;
      setState(() {
        _cohorts = loadedCohorts;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _showCreateCohortModal() async {
    if (_programs.isEmpty) {
      ECSnackbar.show(
        context,
        message: 'Create a Mentorship Program first before scheduling a cohort.',
        type: ECSnackbarType.info,
      );
      context.go(RouteNames.mentorPrograms);
      return;
    }

    final nameCtrl = TextEditingController();
    final capacityCtrl = TextEditingController(text: '25');
    String selectedProgramId = _programs.first['id'] as String;
    int selectedDay = 7; // Sunday default
    String startTime = '19:00:00';
    String endTime = '20:30:00';

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Schedule New Cohort'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedProgramId,
                    decoration: const InputDecoration(labelText: 'Program'),
                    items: _programs
                        .map(
                          (p) => DropdownMenuItem<String>(
                            value: p['id'] as String,
                            child: Text(
                              (p['title'] as String?) ?? 'Program',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedProgramId = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ECTextField(
                    controller: nameCtrl,
                    label: 'Cohort Name',
                    hint: 'e.g. Autumn Discipleship Circle — Cohort A',
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedDay,
                    decoration: const InputDecoration(
                      labelText: 'Weekly Audio Fellowship Day',
                    ),
                    items: List.generate(
                      7,
                      (index) => DropdownMenuItem<int>(
                        value: index + 1,
                        child: Text(_dayNames[index]),
                      ),
                    ),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedDay = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  ECTextField(
                    controller: capacityCtrl,
                    label: 'Max Disciples Capacity',
                    hint: '25',
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ECButton(
              label: 'Launch Cohort',
              icon: Icons.check_rounded,
              size: ECButtonSize.small,
              onPressed: () async {
                final name = nameCtrl.text.trim().isEmpty
                    ? 'Discipleship Cohort'
                    : nameCtrl.text.trim();
                final cap = int.tryParse(capacityCtrl.text.trim()) ?? 25;
                final now = DateTime.now();
                final end = now.add(const Duration(days: 28));
                String fmtDate(DateTime d) =>
                    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

                try {
                  await Supabase.instance.client.from('cohort_schedules').insert({
                    'program_id': selectedProgramId,
                    'cohort_name': name,
                    'start_date': fmtDate(now),
                    'end_date': fmtDate(end),
                    'meeting_day_of_week': selectedDay,
                    'meeting_start_time': startTime,
                    'meeting_end_time': endTime,
                    'timezone': 'UTC',
                    'max_capacity': cap,
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) {
                    ECSnackbar.show(
                      ctx,
                      message: 'Failed to create cohort: $e',
                      type: ECSnackbarType.error,
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );

    if (created == true) {
      await _load();
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Cohort scheduled and live!',
          type: ECSnackbarType.success,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget listBody;
    if (_isLoading) {
      listBody = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      listBody = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error loading cohorts: $_error'),
            const SizedBox(height: 12),
            ECButton(label: 'Retry', onPressed: _load),
          ],
        ),
      );
    } else if (_cohorts.isEmpty) {
      listBody = ECEmptyState(
        title: 'No Cohorts Scheduled Yet',
        message:
            'Create your first discipleship cohort schedule to start gathering and shepherding believers.',
        actionLabel: '+ Schedule First Cohort',
        onAction: _showCreateCohortModal,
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
            final prog = c['programs'] as Map?;
            final progTitle = (prog?['title'] as String?) ?? '';
            final cohortTitle =
                (c['cohort_name'] ?? c['title'] ?? c['name'] ?? 'Cohort')
                    as String;
            final dayIdx =
                ((c['meeting_day_of_week'] as num?)?.toInt() ?? 7).clamp(1, 7) -
                    1;
            final dayName = _dayNames[dayIdx];
            final cap = c['max_capacity'] ?? c['capacity'] ?? c['max_students'] ?? 25;
            final enrolled = c['enrolled_count'] ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ECCard(
                title: cohortTitle,
                subtitle: progTitle.isNotEmpty
                    ? '$progTitle • Every $dayName'
                    : 'Weekly Audio Fellowship • Every $dayName',
                action: const ECBadge(
                  label: 'ACTIVE',
                  variant: ECBadgeVariant.success,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Disciples Enrolled: $enrolled / $cap',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    ECButton(
                      label: 'Open Audio Studio',
                      icon: Icons.headset_mic_rounded,
                      size: ECButtonSize.small,
                      variant: ECButtonVariant.secondary,
                      onPressed: () => context.go(RouteNames.mentorLiveSessions),
                    ),
                  ],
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
                            'Manage group capacity, weekly live audio fellowship schedules, and enrolled disciples.',
                          ),
                        ],
                      ),
                    ),
                    ECButton(
                      label: 'Schedule New Cohort',
                      icon: Icons.add,
                      onPressed: _showCreateCohortModal,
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
