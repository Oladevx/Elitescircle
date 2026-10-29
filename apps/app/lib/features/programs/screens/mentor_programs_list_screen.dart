import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/features/programs/screens/program_editor_screen.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Mentor Program Management List Screen — backed by Supabase `programs`.
class MentorProgramsListScreen extends ConsumerStatefulWidget {
  const MentorProgramsListScreen({super.key});

  @override
  ConsumerState<MentorProgramsListScreen> createState() =>
      _MentorProgramsListScreenState();
}

class _MentorProgramsListScreenState
    extends ConsumerState<MentorProgramsListScreen> {
  List<Map<String, dynamic>> _programs = [];
  bool _isLoading = true;
  String? _error;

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
      if (mentorId == null) throw Exception('Please sign in again.');
      final rows = await client
          .from('programs')
          .select('*, enrollments(count)')
          .eq('mentor_id', mentorId)
          .order('created_at', ascending: false);

      final list = (rows as List).map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        final enrollAgg = map['enrollments'];
        int count = (map['enrolled_count'] as num?)?.toInt() ?? 0;
        if (enrollAgg is List && enrollAgg.isNotEmpty) {
          count = (enrollAgg.first['count'] as num?)?.toInt() ?? count;
        }
        map['enrolledCount'] = count;
        return map;
      }).toList();

      if (!mounted) return;
      setState(() {
        _programs = list;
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

  Future<void> _publishProgram(Map<String, dynamic> program) async {
    try {
      final id = program['id'] as String;
      await Supabase.instance.client.from('programs').update({
        'status': 'published',
        'published_at': DateTime.now().toIso8601String(),
      }).eq('id', id);

      if (!mounted) return;
      setState(() {
        program['status'] = 'published';
      });
      ECSnackbar.show(
        context,
        message: 'Program "${program['title']}" is now LIVE in the Mentor Directory!',
        type: ECSnackbarType.success,
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final msg = e.message.contains('Unverified mentors cannot publish paid programs')
          ? 'Paid programs require mentor verification. Edit the program price to \$0 (Free) to publish immediately.'
          : e.message;
      ECSnackbar.show(context, message: msg, type: ECSnackbarType.error);
    } catch (e) {
      if (!mounted) return;
      ECSnackbar.show(
        context,
        message: 'Could not publish: $e',
        type: ECSnackbarType.error,
      );
    }
  }

  Future<void> _updateStatus(Map<String, dynamic> program, String newStatus, String msg) async {
    try {
      final id = program['id'] as String;
      await Supabase.instance.client
          .from('programs')
          .update({'status': newStatus}).eq('id', id);
      if (!mounted) return;
      setState(() {
        program['status'] = newStatus;
      });
      ECSnackbar.show(context, message: msg);
    } catch (e) {
      if (!mounted) return;
      ECSnackbar.show(
        context,
        message: 'Could not update program: $e',
        type: ECSnackbarType.error,
      );
    }
  }

  void _archiveProgram(Map<String, dynamic> program) {
    final activeCount = (program['enrolledCount'] as int?) ?? 0;
    if (activeCount > 0 && program['status'] == 'published') {
      ECModal.show<void>(
        context: context,
        title: 'Active Enrollments Protection',
        child: Text(
          'Cannot archive "${program['title']}" while $activeCount students are actively enrolled. Please close enrollment first.',
        ),
        actions: [
          ECButton(
            label: 'Close Enrollment First',
            variant: ECButtonVariant.secondary,
            onPressed: () {
              Navigator.of(context).pop();
              _updateStatus(program, 'closed', 'Enrollment closed.');
            },
          ),
          ECButton(
            label: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
      return;
    }

    _updateStatus(program, 'archived', 'Program archived.');
  }

  Future<void> _openEditor([Map<String, dynamic>? program]) async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => ProgramEditorScreen(program: program),
      ),
    );
    if (result != null) {
      await _load();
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
      appBar: AppBar(
        title: const Text('Program Management'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: ECButton(
              label: 'Create Program',
              icon: Icons.add_rounded,
              size: ECButtonSize.small,
              onPressed: () => _openEditor(),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _programs.isEmpty
            ? ListView(
                children: [
                  const SizedBox(height: 64),
                  ECEmptyState(
                    title: 'No Programs Created',
                    message:
                        'Create your first mentorship program or discipleship cohort so students can discover and join you.',
                    actionLabel: 'Create Program',
                    onAction: () => _openEditor(),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: _programs.length,
                itemBuilder: (context, index) {
                  final item = _programs[index];
                  final priceCents =
                      ((item['price_cents'] ?? item['priceCents'] ?? 0) as num)
                          .toInt();
                  final currency = (item['currency'] as String?) ?? 'USD';
                  final priceStr = priceCents == 0
                      ? 'FREE'
                      : formatCents(priceCents, currency: currency);
                  final maxStu = item['max_students'] ?? item['maxStudents'];

                  ECBadgeVariant badgeVariant;
                  switch (item['status']) {
                    case 'published':
                      badgeVariant = ECBadgeVariant.success;
                    case 'full':
                      badgeVariant = ECBadgeVariant.warning;
                    case 'closed':
                      badgeVariant = ECBadgeVariant.error;
                    case 'archived':
                      badgeVariant = ECBadgeVariant.outline;
                    case 'draft':
                    default:
                      badgeVariant = ECBadgeVariant.primary;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: ECCard(
                      title: (item['title'] as String?) ?? 'Untitled',
                      subtitle:
                          '${((item['type'] as String?) ?? 'cohort').replaceAll('_', ' ').toUpperCase()} • $priceStr',
                      action: ECBadge(
                        label: ((item['status'] as String?) ?? 'draft')
                            .toUpperCase(),
                        variant: badgeVariant,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (item['description'] as String?) ?? '',
                            style: theme.textTheme.bodyMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Icon(Icons.people_outline_rounded,
                                  size: 16, color: theme.colorScheme.primary),
                              const SizedBox(width: 4),
                              Text(
                                'Disciples Enrolled: ${item['enrolledCount'] ?? 0}${maxStu != null ? " / $maxStu" : ""}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            alignment: WrapAlignment.end,
                            children: [
                              ECButton(
                                label: 'Edit',
                                icon: Icons.edit_outlined,
                                variant: ECButtonVariant.secondary,
                                size: ECButtonSize.small,
                                onPressed: () => _openEditor(item),
                              ),
                              if (item['status'] != 'published')
                                ECButton(
                                  label: 'Publish Live',
                                  icon: Icons.rocket_launch_rounded,
                                  size: ECButtonSize.small,
                                  onPressed: () => _publishProgram(item),
                                ),
                              if (item['status'] != 'archived')
                                ECButton(
                                  label: 'Archive',
                                  variant: ECButtonVariant.ghost,
                                  size: ECButtonSize.small,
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
      ),
    );
  }
}
