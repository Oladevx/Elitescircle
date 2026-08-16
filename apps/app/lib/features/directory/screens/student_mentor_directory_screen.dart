import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/payments/widgets/payment_checkout_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

class DirectoryProgram {
  const DirectoryProgram({
    required this.id,
    required this.title,
    required this.priceCents,
    required this.currency,
  });

  final String id;
  final String title;
  final int priceCents;
  final String currency;

  String get priceFormatted =>
      NumberFormat.simpleCurrency(name: currency).format(priceCents / 100);
}

class MentorDirectoryEntry {
  const MentorDirectoryEntry({
    required this.mentorUserId,
    required this.displayName,
    required this.ministryName,
    required this.bio,
    required this.avatarUrl,
    required this.programs,
  });

  final String mentorUserId;
  final String displayName;
  final String? ministryName;
  final String? bio;
  final String? avatarUrl;
  final List<DirectoryProgram> programs;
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
      final response = await _client
          .from('mentor_profiles')
          .select(
            'user_id, ministry_name, '
            'profiles(display_name, bio, avatar_url), '
            'programs(id, title, price_cents, currency, status, deleted_at)',
          )
          .eq('verification_status', 'verified');

      final entries = (response as List)
          .map((row) => _entryFromJson(row as Map<String, dynamic>))
          .where((e) => e.programs.isNotEmpty)
          .toList()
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

  MentorDirectoryEntry _entryFromJson(Map<String, dynamic> json) {
    final profile = (json['profiles'] as Map<String, dynamic>?) ?? const {};
    final programs = ((json['programs'] as List?) ?? const [])
        .map((p) => p as Map<String, dynamic>)
        .where((p) =>
            p['status'] == 'published' && p['deleted_at'] == null)
        .map((p) => DirectoryProgram(
              id: p['id'] as String,
              title: p['title'] as String? ?? 'Mentorship Program',
              priceCents: (p['price_cents'] as num?)?.toInt() ?? 0,
              currency: p['currency'] as String? ?? 'USD',
            ))
        .toList();

    return MentorDirectoryEntry(
      mentorUserId: json['user_id'] as String,
      displayName: (profile['display_name'] as String?) ?? 'Mentor',
      ministryName: json['ministry_name'] as String?,
      bio: profile['bio'] as String?,
      avatarUrl: profile['avatar_url'] as String?,
      programs: programs,
    );
  }

  void _openCheckout(MentorDirectoryEntry mentor, DirectoryProgram program) {
    PaymentCheckoutModal.show(
      context,
      programId: program.id,
      programTitle: program.title,
      priceCents: program.priceCents,
      currency: program.currency,
      mentorName: mentor.displayName,
    );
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
        ...m.programs.map((p) => p.title),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentor Directory'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Connect with Verified Faith-Based Mentors',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Browse published mentorship programs from mentors who have '
                'completed our verification process.',
              ),
              const SizedBox(height: AppSpacing.lg),
              ECTextField(
                controller: _searchController,
                label: 'Search Mentors',
                hint: 'Search by name, ministry, or program',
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
      return const ECEmptyState(
        title: 'No mentors available yet',
        message:
            'Verified mentors will appear here once they publish their '
            'programs. Check back soon.',
        icon: Icons.people_outline_rounded,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMentors,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 3 : 1,
          childAspectRatio: isDesktop ? 0.9 : 1.3,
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
                  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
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
                      Text(
                        mentor.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              program.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (mentor.bio?.isNotEmpty ?? false) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                mentor.bio!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ],
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${program.priceFormatted}${mentor.programs.length > 1 ? '+' : ''}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                ECButton(
                  label: 'Enroll',
                  size: ECButtonSize.small,
                  onPressed: () => _openCheckout(mentor, program),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
