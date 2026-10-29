import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/payments/widgets/payment_checkout_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

class DirectoryProgram {
  const DirectoryProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.priceCents,
    required this.currency,
    this.type = 'cohort',
  });

  final String id;
  final String title;
  final String description;
  final int priceCents;
  final String currency;
  final String type;

  bool get isFree => priceCents <= 0;

  String get priceFormatted => isFree
      ? 'FREE'
      : NumberFormat.simpleCurrency(name: currency).format(priceCents / 100);
}

class MentorDirectoryEntry {
  const MentorDirectoryEntry({
    required this.mentorUserId,
    required this.displayName,
    required this.ministryName,
    required this.bio,
    required this.avatarUrl,
    required this.programs,
    this.isVerified = true,
  });

  final String mentorUserId;
  final String displayName;
  final String? ministryName;
  final String? bio;
  final String? avatarUrl;
  final List<DirectoryProgram> programs;
  final bool isVerified;
}

class StudentMentorDirectoryScreen extends StatefulWidget {
  const StudentMentorDirectoryScreen({super.key});

  @override
  State<StudentMentorDirectoryScreen> createState() =>
      _StudentMentorDirectoryScreenState();
}

class _StudentMentorDirectoryScreenState
    extends State<StudentMentorDirectoryScreen> {
  final _searchController = TextEditingController();
  final SupabaseClient _client = Supabase.instance.client;

  bool _isLoading = true;
  String? _error;
  List<MentorDirectoryEntry> _mentors = [];
  Set<String> _enrolledProgramIds = {};
  String? _enrollingProgramId;

  @override
  void initState() {
    super.initState();
    _loadMentors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMentors() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final userId = _client.auth.currentUser?.id;
      if (userId != null) {
        try {
          final enrolledRows = await _client
              .from('enrollments')
              .select('program_id')
              .eq('student_id', userId);
          _enrolledProgramIds = (enrolledRows as List)
              .map((r) => (r as Map)['program_id'] as String?)
              .whereType<String>()
              .toSet();
        } catch (_) {}
      }

      // Query all published programs directly so no published program is hidden
      final progRows = await _client
          .from('programs')
          .select('id, mentor_id, title, description, type, price_cents, currency, status, deleted_at')
          .eq('status', 'published');

      final publishedPrograms = (progRows as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .where((p) => p['deleted_at'] == null)
          .toList();

      final mentorIds = publishedPrograms
          .map((p) => p['mentor_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();

      final profileByUserId = <String, Map<String, dynamic>>{};
      final mentorMetaByUserId = <String, Map<String, dynamic>>{};

      if (mentorIds.isNotEmpty) {
        try {
          final profs = await _client
              .from('profiles')
              .select('user_id, display_name, bio, avatar_url')
              .inFilter('user_id', mentorIds);
          for (final p in (profs as List)) {
            final m = Map<String, dynamic>.from(p as Map);
            final uid = m['user_id'] as String?;
            if (uid != null) profileByUserId[uid] = m;
          }
        } catch (_) {}

        try {
          final mProfs = await _client
              .from('mentor_profiles')
              .select('user_id, ministry_name, verification_status')
              .inFilter('user_id', mentorIds);
          for (final mp in (mProfs as List)) {
            final m = Map<String, dynamic>.from(mp as Map);
            final uid = m['user_id'] as String?;
            if (uid != null) mentorMetaByUserId[uid] = m;
          }
        } catch (_) {}
      }

      // Group published programs by mentor
      final programsByMentor = <String, List<DirectoryProgram>>{};
      for (final p in publishedPrograms) {
        final mid = (p['mentor_id'] as String?) ?? '';
        if (mid.isEmpty) continue;
        programsByMentor.putIfAbsent(mid, () => []).add(
              DirectoryProgram(
                id: p['id'] as String,
                title: (p['title'] as String?) ?? 'Mentorship Program',
                description: (p['description'] as String?) ?? '',
                priceCents: (p['price_cents'] as num?)?.toInt() ?? 0,
                currency: (p['currency'] as String?) ?? 'USD',
                type: (p['type'] as String?) ?? 'cohort',
              ),
            );
      }

      final entries = programsByMentor.entries.map((e) {
        final mid = e.key;
        final prof = profileByUserId[mid] ?? const {};
        final mMeta = mentorMetaByUserId[mid] ?? const {};
        return MentorDirectoryEntry(
          mentorUserId: mid,
          displayName: (prof['display_name'] as String?)?.isNotEmpty == true
              ? prof['display_name'] as String
              : ((mMeta['ministry_name'] as String?) ?? 'Kingdom Mentor'),
          ministryName: mMeta['ministry_name'] as String?,
          bio: prof['bio'] as String?,
          avatarUrl: prof['avatar_url'] as String?,
          programs: e.value,
          isVerified: (mMeta['verification_status'] as String?) == 'verified',
        );
      }).toList()
        ..sort((a, b) => a.displayName.compareTo(b.displayName));

      if (!mounted) return;
      setState(() {
        _mentors = entries;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the mentor directory. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleEnroll(
    MentorDirectoryEntry mentor,
    DirectoryProgram program,
  ) async {
    if (_enrolledProgramIds.contains(program.id)) {
      context.go('/student/learning/${program.id}');
      return;
    }

    if (program.isFree) {
      await _enrollFreeDirectly(program);
      return;
    }

    await PaymentCheckoutModal.show(
      context,
      programId: program.id,
      programTitle: program.title,
      priceCents: program.priceCents,
      currency: program.currency,
      mentorName: mentor.displayName,
    );
    await _loadMentors();
  }

  Future<void> _enrollFreeDirectly(DirectoryProgram program) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      ECSnackbar.show(
        context,
        message: 'Please sign in to join this program.',
        type: ECSnackbarType.error,
      );
      return;
    }

    setState(() => _enrollingProgramId = program.id);
    try {
      try {
        await _client.rpc(
          'enroll_student_atomic',
          params: {
            'p_program_id': program.id,
            'p_student_id': userId,
            'p_is_free': true,
          },
        );
      } catch (_) {
        await _client.from('enrollments').insert({
          'program_id': program.id,
          'student_id': userId,
          'status': 'active',
        });
      }

      if (!mounted) return;
      setState(() {
        _enrolledProgramIds.add(program.id);
        _enrollingProgramId = null;
      });
      ECSnackbar.show(
        context,
        message: 'Enrolled in "${program.title}"! Opening your classroom...',
        type: ECSnackbarType.success,
      );
      context.go('/student/learning/${program.id}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _enrollingProgramId = null);
      if (e.toString().contains('ALREADY_ENROLLED') ||
          e.toString().contains('duplicate key')) {
        setState(() => _enrolledProgramIds.add(program.id));
        context.go('/student/learning/${program.id}');
        return;
      }
      ECSnackbar.show(
        context,
        message: 'Could not enroll: $e',
        type: ECSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final query = _searchController.text.toLowerCase();

    final filtered = _mentors.where((m) {
      if (query.isEmpty) return true;
      final haystack = [
        m.displayName,
        m.ministryName ?? '',
        m.bio ?? '',
        ...m.programs.map((p) => '${p.title} ${p.description}'),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    return Scaffold(
      body: Center(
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
                          'Explore Mentors & Discipleship Cohorts',
                          style:
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'Join live audio fellowship cohorts, structured scripture study, and 1-on-1 spiritual mentorship.',
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Refresh Directory',
                    onPressed: _loadMentors,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ECTextField(
                controller: _searchController,
                label: 'Search Mentors or Cohorts',
                hint: 'Search by mentor name, ministry, or topic...',
                prefixIcon: const Icon(Icons.search_rounded),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(child: _buildBody(isDesktop, filtered)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isDesktop, List<MentorDirectoryEntry> mentors) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return ECEmptyState(
        title: 'Something went wrong',
        message: _error!,
        icon: Icons.error_outline_rounded,
        actionLabel: 'Retry',
        onAction: _loadMentors,
      );
    }

    if (mentors.isEmpty) {
      return ECEmptyState(
        title: 'No Published Cohorts Yet',
        message:
            'Mentors appear here as soon as they publish a discipleship program from the Mentor Console.',
        icon: Icons.people_outline_rounded,
        actionLabel: 'Refresh Directory',
        onAction: _loadMentors,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMentors,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 3 : 1,
          childAspectRatio: isDesktop ? 0.85 : 1.15,
          crossAxisSpacing: AppSpacing.lg,
          mainAxisSpacing: AppSpacing.lg,
        ),
        itemCount: mentors.length,
        itemBuilder: (context, index) =>
            _buildMentorCard(context, mentors[index]),
      ),
    );
  }

  Widget _buildMentorCard(BuildContext context, MentorDirectoryEntry mentor) {
    final program = mentor.programs.first;
    final theme = Theme.of(context);
    final isEnrolled = _enrolledProgramIds.contains(program.id);
    final isEnrolling = _enrollingProgramId == program.id;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.12),
                  child: Text(
                    mentor.displayName.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              mentor.displayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (mentor.isVerified) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                      if (mentor.ministryName?.isNotEmpty ?? false)
                        Text(
                          mentor.ministryName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                ECBadge(
                  label: program.type.replaceAll('_', ' ').toUpperCase(),
                  variant: ECBadgeVariant.primary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              program.title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              program.description.isNotEmpty
                  ? program.description
                  : (mentor.bio ?? 'Structured Christian mentorship & live audio fellowship.'),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            const Spacer(),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    program.priceFormatted,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: program.isFree
                          ? const Color(0xFF10B981)
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                ECButton(
                  label: isEnrolled
                      ? 'Open Classroom'
                      : (program.isFree ? 'Join Free' : 'Enroll'),
                  icon: isEnrolled
                      ? Icons.play_lesson_rounded
                      : Icons.arrow_forward_rounded,
                  isLoading: isEnrolling,
                  size: ECButtonSize.small,
                  onPressed: isEnrolling
                      ? null
                      : () => _handleEnroll(mentor, program),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
