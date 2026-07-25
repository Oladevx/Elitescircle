import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// World-Class Public Mentor Directory Screen for ElitesCircle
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
    'Marketplace Executives',
    'Kingdom Economists',
    'Theological Scholars',
  ];

  final List<Map<String, dynamic>> _mentors = [
    {
      'name': 'Dr. Emmanuel Vance',
      'role': 'Senior Pastor & Executive Chair',
      'domain': 'Marketplace Governance & Pastoral Strategy',
      'cohorts': '24 Mastermind Cohorts',
      'initial': 'E',
      'category': 'Senior Pastors',
    },
    {
      'name': 'Pastor Hannah Wright',
      'role': 'Dean of Kingdom Economics',
      'domain': 'Covenant Stewardship & Enterprise Growth',
      'cohorts': '18 Mastermind Cohorts',
      'initial': 'H',
      'category': 'Kingdom Economists',
    },
    {
      'name': 'Dr. Sarah Vance',
      'role': 'Executive Ethics Scholar',
      'domain': 'Corporate Governance & Discipleship',
      'cohorts': '32 Mastermind Cohorts',
      'initial': 'S',
      'category': 'Theological Scholars',
    },
    {
      'name': 'David K. O\'Connor',
      'role': 'Founder & Tech Executive',
      'domain': 'Enterprise Scaling & Sovereign Tech',
      'cohorts': '14 Mastermind Cohorts',
      'initial': 'D',
      'category': 'Marketplace Executives',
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
        title: Text('Vetted Faculty Directory', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Learn from Verified Christian Leaders', style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 32 : 24, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 6),
                Text('Every faculty mentor undergoes multi-stage pastoral and professional background verification.', style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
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
                label: 'View Profile',
                size: ECButtonSize.small,
                variant: ECButtonVariant.ghost,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
