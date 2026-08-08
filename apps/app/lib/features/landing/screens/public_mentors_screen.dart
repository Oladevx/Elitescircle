import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// Public mentor directory screen for ElitesCircle.
class PublicMentorsScreen extends StatefulWidget {
  const PublicMentorsScreen({super.key});

  @override
  State<PublicMentorsScreen> createState() => _PublicMentorsScreenState();
}

class _PublicMentorsScreenState extends State<PublicMentorsScreen> {
  String _selectedCategory = 'All Faculty';

  final List<String> _categories = [
    'All Faculty',
    'Senior Pastors',
    'Business Leaders',
    'Stewardship Advisors',
    'Pastoral Coaches',
  ];

  final List<Map<String, dynamic>> _mentors = [
    {
      'name': 'Dr. Emmanuel Vance',
      'role': 'Senior Pastor & Leadership Mentor',
      'domain': 'Pastoral Care & Strategic Governance',
      'cohorts': '24 Active Mentorship Cohorts',
      'initial': 'E',
      'category': 'Senior Pastors',
    },
    {
      'name': 'Pastor Hannah Wright',
      'role': 'Stewardship & Economics Mentor',
      'domain': 'Biblical Stewardship & Enterprise Growth',
      'cohorts': '18 Active Mentorship Cohorts',
      'initial': 'H',
      'category': 'Stewardship Advisors',
    },
    {
      'name': 'Dr. Sarah Vance',
      'role': 'Pastoral Wellness & Team Coach',
      'domain': 'Leadership Resilience & Team Dynamics',
      'cohorts': '32 Active Mentorship Cohorts',
      'initial': 'S',
      'category': 'Pastoral Coaches',
    },
    {
      'name': 'David K. O\'Connor',
      'role': 'Business Founder & Tech Leader',
      'domain': 'Ethical Enterprise Scaling & Tech Strategy',
      'cohorts': '14 Active Mentorship Cohorts',
      'initial': 'D',
      'category': 'Business Leaders',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    final filtered = _selectedCategory == 'All Faculty'
        ? _mentors
        : _mentors.where((m) => m['category'] == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Christian Mentors & Faculty', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Walk with Verified Christian Mentors', style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 32 : 22, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 6),
                Text('Every mentor is a proven leader committed to walking with you in wisdom, integrity, and faith.', style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                const SizedBox(height: 24),

                // Category Filter Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((c) {
                      final isSelected = c == _selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c, style: GoogleFonts.inter(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500)),
                          selected: isSelected,
                          selectedColor: primary,
                          labelStyle: TextStyle(color: isSelected ? Colors.white : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                          onSelected: (_) => setState(() => _selectedCategory = c),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),

                // Mentor Cards Grid
                GridView.count(
                  crossAxisCount: isDesktop ? 2 : 1,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  childAspectRatio: isDesktop ? 2.4 : 2.2,
                  physics: const NeverScrollableScrollPhysics(),
                  children: filtered.map((m) => _MentorDetailCard(m: m, isDark: isDark, primary: primary)).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MentorDetailCard extends StatelessWidget {
  const _MentorDetailCard({required this.m, required this.isDark, required this.primary});
  final Map<String, dynamic> m;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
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
                child: Text(m['initial'] as String, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: primary)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(m['name'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF34D399)),
                      ],
                    ),
                    Text(m['role'] as String, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: primary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          Text(m['domain'] as String, style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), maxLines: 2, overflow: TextOverflow.ellipsis),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(m['cohorts'] as String, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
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
