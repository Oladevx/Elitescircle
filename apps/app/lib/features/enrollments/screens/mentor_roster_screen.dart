import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_avatar.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

import 'package:elites_circle_app/core/network/dio_client.dart';
class _RosterEntry {
  const _RosterEntry({
    required this.studentName,
    required this.programTitle,
    required this.enrolledAt,
    required this.status,
    this.cohortName,
  });

  final String studentName;
  final String programTitle;
  final DateTime enrolledAt;
  final String status;
  final String? cohortName;
}

/// Student roster across the signed-in mentor's programs, loaded from the
//  enrollments API (which verifies program ownership server-side).
class MentorRosterScreen extends StatefulWidget {
  const MentorRosterScreen({super.key});

  @override
  State<MentorRosterScreen> createState() => _MentorRosterScreenState();
}

class _MentorRosterScreenState extends State<MentorRosterScreen> {
  final _searchController = TextEditingController();
  final SupabaseClient _client = Supabase.instance.client;
  late final Dio _dio = createDio();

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
    _dio.close();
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
          .map((p) => (p as Map<String, dynamic>))
          .toList();

      final entries = <_RosterEntry>[];
      final token = _client.auth.currentSession?.accessToken;
      for (final program in programs) {
        final response = await _dio.get<List<dynamic>>(
          '${AppConfig.apiBaseUrl}/enrollments/program/${program['id']}/roster',
          options: authOptions(token),
        );

        for (final row in (response.data ?? const <dynamic>[])) {
          final e = row as Map<String, dynamic>;
          final profile = (e['profiles'] as Map<String, dynamic>?) ?? const {};
          final cohort = (e['cohort_schedules'] as Map<String, dynamic>?) ?? const {};
          entries.add(_RosterEntry(
            studentName: (profile['display_name'] as String?) ?? 'Student',
            programTitle: (program['title'] as String?) ?? 'Program',
            enrolledAt:
                DateTime.tryParse((e['enrolled_at'] ?? '').toString()) ??
                    DateTime.now(),
            status: (e['status'] as String?) ?? 'active',
            cohortName: cohort['cohort_name'] as String?,
          ));
        }
      }

      entries.sort((a, b) => b.enrolledAt.compareTo(a.enrolledAt));

      if (!mounted) return;
      setState(() {
        _roster = entries;
        _isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.response?.data is Map &&
                (e.response!.data as Map)['message'] is String
            ? (e.response!.data as Map)['message'] as String
            : 'Could not load your roster. Check your connection and try again.';
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your roster. Check your connection and try again.';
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
      appBar: AppBar(title: const Text('Student Roster')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ECTextField(
              controller: _searchController,
              hint: 'Search enrolled students by name or program...',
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
                                        ? 'No Students Yet'
                                        : 'No Students Found',
                                    message: _roster.isEmpty
                                        ? 'Students appear here once they enroll in one of your published programs.'
                                        : 'No enrollments match your search query.',
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg),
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
    final isPending = entry.status == 'pending_payment' ||
        entry.status == 'pending';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ECCard(
        title: entry.studentName,
        subtitle:
            'Enrolled ${DateFormat.yMMMd().format(entry.enrolledAt)} • ${entry.programTitle}',
        action: ECBadge(
          label: isPending ? 'PENDING PAYMENT' : entry.status.toUpperCase(),
          variant:
              isPending ? ECBadgeVariant.warning : ECBadgeVariant.success,
        ),
        child: Row(
          children: [
            ECAvatar(name: entry.studentName),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                entry.cohortName != null
                    ? 'Cohort: ${entry.cohortName}'
                    : 'Self-paced program',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
