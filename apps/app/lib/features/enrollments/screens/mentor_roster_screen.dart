import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_avatar.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

class _RosterEntry {
  const _RosterEntry({
    required this.studentName,
    required this.programTitle,
    required this.enrolledAt,
    required this.status,
    required this.progressPercent,
    this.cohortName,
  });

  final String studentName;
  final String programTitle;
  final DateTime enrolledAt;
  final String status;
  final int progressPercent;
  final String? cohortName;
}

/// Student roster across the signed-in mentor's programs, loaded directly
/// from Supabase `enrollments` with RLS program-ownership enforcement.
class MentorRosterScreen extends StatefulWidget {
  const MentorRosterScreen({super.key});

  @override
  State<MentorRosterScreen> createState() => _MentorRosterScreenState();
}

class _MentorRosterScreenState extends State<MentorRosterScreen> {
  final _searchController = TextEditingController();
  final SupabaseClient _client = Supabase.instance.client;

  bool _isLoading = true;
  String? _error;
  List<_RosterEntry> _roster = [];

  @override
  void initState() {
    super.initState();
    _loadRoster();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRoster() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mentorId = _client.auth.currentUser?.id;
      if (mentorId == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Please sign in again to view your roster.';
          _isLoading = false;
        });
        return;
      }

      final programsResponse = await _client
          .from('programs')
          .select('id, title')
          .eq('mentor_id', mentorId);

      final programs = (programsResponse as List)
          .map((p) => Map<String, dynamic>.from(p as Map))
          .toList();

      if (programs.isEmpty) {
        if (!mounted) return;
        setState(() {
          _roster = [];
          _isLoading = false;
        });
        return;
      }

      final programTitleById = <String, String>{
        for (final p in programs)
          p['id'] as String: (p['title'] as String?) ?? 'Program',
      };

      final rows = await _client
          .from('enrollments')
          .select('*')
          .inFilter('program_id', programTitleById.keys.toList())
          .order('enrolled_at', ascending: false);

      final enrollments = (rows as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();

      final studentIds = enrollments
          .map((e) => e['student_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();

      final studentNameById = <String, String>{};
      if (studentIds.isNotEmpty) {
        try {
          final profs = await _client
              .from('profiles')
              .select('user_id, display_name')
              .inFilter('user_id', studentIds);
          for (final p in (profs as List)) {
            final pm = p as Map<String, dynamic>;
            final uid = pm['user_id'] as String?;
            final name = pm['display_name'] as String?;
            if (uid != null && name != null && name.isNotEmpty) {
              studentNameById[uid] = name;
            }
          }
        } catch (_) {}
      }

      final entries = enrollments.map((e) {
        final sid = (e['student_id'] as String?) ?? '';
        final pid = (e['program_id'] as String?) ?? '';
        return _RosterEntry(
          studentName: studentNameById[sid] ?? 'Disciple',
          programTitle: programTitleById[pid] ?? 'Mentorship Program',
          enrolledAt:
              DateTime.tryParse((e['enrolled_at'] ?? '').toString()) ??
                  DateTime.now(),
          status: (e['status'] as String?) ?? 'active',
          progressPercent: ((e['progress_percent'] as num?)?.toInt() ?? 0).clamp(0, 100),
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _roster = entries;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your roster: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = _searchController.text.trim().toLowerCase();
    final filtered = _roster.where((entry) {
      return search.isEmpty ||
          entry.studentName.toLowerCase().contains(search) ||
          entry.programTitle.toLowerCase().contains(search);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discipleship Roster'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadRoster,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ECTextField(
              controller: _searchController,
              hint: 'Search enrolled disciples by name or program...',
              prefixIcon: const Icon(Icons.search_rounded),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ECEmptyState(
                        title: 'Something went wrong',
                        message: _error!,
                        icon: Icons.error_outline_rounded,
                        actionLabel: 'Retry',
                        onAction: _loadRoster,
                      )
                    : RefreshIndicator(
                        onRefresh: _loadRoster,
                        child: filtered.isEmpty
                            ? ListView(
                                children: [
                                  const SizedBox(height: 64),
                                  ECEmptyState(
                                    title: _roster.isEmpty
                                        ? 'No Enrolled Disciples Yet'
                                        : 'No Matching Disciples',
                                    message: _roster.isEmpty
                                        ? 'Disciples appear here automatically as soon as they enroll in one of your published programs.'
                                        : 'No enrollments match your search query.',
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) =>
                                    _buildRosterRow(context, filtered[index]),
                              ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRosterRow(BuildContext context, _RosterEntry entry) {
    final isPending =
        entry.status == 'pending_payment' || entry.status == 'pending';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ECCard(
        title: entry.studentName,
        subtitle:
            'Enrolled ${DateFormat.yMMMd().format(entry.enrolledAt)} • ${entry.programTitle}',
        action: ECBadge(
          label: isPending ? 'PENDING PAYMENT' : entry.status.toUpperCase(),
          variant: isPending ? ECBadgeVariant.warning : ECBadgeVariant.success,
        ),
        child: Row(
          children: [
            ECAvatar(name: entry.studentName),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.cohortName != null
                        ? 'Cohort: ${entry.cohortName}'
                        : 'Curriculum Progress: ${entry.progressPercent}%',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: entry.progressPercent / 100.0,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
