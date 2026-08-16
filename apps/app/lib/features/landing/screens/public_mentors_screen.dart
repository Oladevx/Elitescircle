import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

class _PublicMentorEntry {
  const _PublicMentorEntry({
    required this.name,
    required this.ministryName,
    required this.programTitle,
    required this.priceCents,
    required this.currency,
    required this.programCount,
  });

  final String name;
  final String? ministryName;
  final String programTitle;
  final int priceCents;
  final String currency;
  final int programCount;
}

/// Public mentor directory — shows real, verified mentors and their published
/// programs straight from the database. No seeded or fictional profiles.
class PublicMentorsScreen extends StatefulWidget {
  const PublicMentorsScreen({super.key});

  @override
  State<PublicMentorsScreen> createState() => _PublicMentorsScreenState();
}

class _PublicMentorsScreenState extends State<PublicMentorsScreen> {
  bool _isLoading = true;
  String? _error;
  List<_PublicMentorEntry> _mentors = [];

  @override
  void initState() {
    super.initState();
    _loadMentors();
  }

  Future<void> _loadMentors() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await Supabase.instance.client
          .from('mentor_profiles')
          .select(
            'user_id, ministry_name, '
            'profiles(display_name), '
            'programs(id, title, price_cents, currency, status, deleted_at)',
          )
          .eq('verification_status', 'verified');

      final entries = <_PublicMentorEntry>[];
      for (final row in (response as List).cast<Map<String, dynamic>>()) {
        final profile = (row['profiles'] as Map<String, dynamic>?) ?? const {};
        final publishedPrograms =
            ((row['programs'] as List?) ?? const []).cast<Map<String, dynamic>>()
                .where((p) =>
                    p['status'] == 'published' && p['deleted_at'] == null)
                .toList();
        if (publishedPrograms.isEmpty) continue;

        final first = publishedPrograms.first;
        entries.add(_PublicMentorEntry(
          name: (profile['display_name'] as String?) ?? 'Mentor',
          ministryName: row['ministry_name'] as String?,
          programTitle: (first['title'] as String?) ?? 'Mentorship Program',
          priceCents: (first['price_cents'] as num?)?.toInt() ?? 0,
          currency: (first['currency'] as String?) ?? 'USD',
          programCount: publishedPrograms.length,
        ));
      }

      entries.sort((a, b) => a.name.compareTo(b.name));

      if (!mounted) return;
      setState(() {
        _mentors = entries;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load mentors right now. Please try again shortly.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Text('Christian Mentors & Faculty',
            style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMentors,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Walk with Verified Christian Mentors',
                      style: GoogleFonts.fraunces(
                          fontSize: isDesktop ? 32 : 22,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight)),
                  const SizedBox(height: 6),
                  Text(
                    'Every mentor listed here has completed our verification process and published at least one mentorship program.',
                    style: GoogleFonts.manrope(
                        fontSize: 13,
                        color: isDark
                            ? AppTheme.onSurfaceDark
                            : AppTheme.onSurfaceLight),
                  ),
                  const SizedBox(height: 28),
                  _buildBody(isDesktop: isDesktop, isDark: isDark, primary: primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required bool isDesktop,
    required bool isDark,
    required Color primary,
  }) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return _StatusCard(
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
        message: _error!,
        isDark: isDark,
        primary: primary,
        actionLabel: 'Retry',
        onAction: _loadMentors,
      );
    }

    if (_mentors.isEmpty) {
      return _StatusCard(
        icon: Icons.people_outline_rounded,
        title: 'Our mentor roster is growing',
        message:
            'Mentors appear on this page once they complete verification and publish a program. '
            'If you are called to mentor, we would love to have you.',
        isDark: isDark,
        primary: primary,
        actionLabel: 'Become a Mentor',
        onAction: () => context.push(RouteNames.signup),
      );
    }

    return GridView.count(
      crossAxisCount: isDesktop ? 2 : 1,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      childAspectRatio: isDesktop ? 2.4 : 2.2,
      physics: const NeverScrollableScrollPhysics(),
      children: _mentors
          .map((m) => _MentorDetailCard(
                mentor: m,
                isDark: isDark,
                primary: primary,
              ))
          .toList(),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.isDark,
    required this.primary,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool isDark;
  final Color primary;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: primary),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: GoogleFonts.fraunces(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppTheme.onBackgroundDark
                      : AppTheme.onBackgroundLight)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                  fontSize: 13,
                  height: 1.5,
                  color: isDark
                      ? AppTheme.onSurfaceDark
                      : AppTheme.onSurfaceLight)),
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            ECButton(
              label: actionLabel!,
              size: ECButtonSize.small,
              variant: ECButtonVariant.ghost,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _MentorDetailCard extends StatelessWidget {
  const _MentorDetailCard({
    required this.mentor,
    required this.isDark,
    required this.primary,
  });

  final _PublicMentorEntry mentor;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final priceFormatted = NumberFormat.simpleCurrency(name: mentor.currency)
        .format(mentor.priceCents / 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: primary.withValues(alpha: 0.2),
                child: Text(
                  mentor.name.substring(0, 1).toUpperCase(),
                  style: GoogleFonts.fraunces(
                      fontWeight: FontWeight.w700, fontSize: 16, color: primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(mentor.name,
                              style: GoogleFonts.fraunces(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppTheme.onBackgroundDark
                                      : AppTheme.onBackgroundLight),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        const Icon(Icons.verified_rounded,
                            size: 16, color: Color(0xFF34D399)),
                      ],
                    ),
                    if (mentor.ministryName?.isNotEmpty ?? false)
                      Text(mentor.ministryName!,
                          style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: primary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          Text(mentor.programTitle,
              style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: isDark
                      ? AppTheme.onSurfaceDark
                      : AppTheme.onSurfaceLight),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$priceFormatted${mentor.programCount > 1 ? '+' : ''} per program',
                style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.onSurfaceDark
                        : AppTheme.onSurfaceLight),
              ),
              ECButton(
                label: 'Get Mentorship',
                size: ECButtonSize.small,
                variant: ECButtonVariant.ghost,
                onPressed: () => context.push(RouteNames.signup),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
