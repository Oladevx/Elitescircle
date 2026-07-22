import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/providers/program_provider.dart';
import 'package:go_router/go_router.dart';

class ProgramDiscoveryScreen extends ConsumerStatefulWidget {
  const ProgramDiscoveryScreen({super.key});

  @override
  ConsumerState<ProgramDiscoveryScreen> createState() => _ProgramDiscoveryScreenState();
}

class _ProgramDiscoveryScreenState extends ConsumerState<ProgramDiscoveryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  ProgramType? _selectedType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final programsAsync = ref.watch(publishedProgramsProvider(_searchQuery.isEmpty ? null : _searchQuery));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.black, size: 20),
            ),
            const SizedBox(width: 12),
            Text('KingdomMentor', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology, color: AppTheme.primaryGold),
            tooltip: 'AI Disciple Assistant',
            onPressed: () => context.go('/ai/chat'),
          ),
          IconButton(
            icon: const Icon(Icons.volunteer_activism, color: AppTheme.primaryGold),
            tooltip: 'Prayer Room',
            onPressed: () => context.go('/prayer'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag, color: AppTheme.primaryGold),
            tooltip: 'Digital Store',
            onPressed: () => context.go('/store'),
          ),
          IconButton(
            icon: const Icon(Icons.dashboard, color: AppTheme.primaryGold),
            tooltip: 'Student Dashboard',
            onPressed: () => context.go('/dashboard'),
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings, color: AppTheme.primaryGold),
            tooltip: 'Admin Center',
            onPressed: () => context.go('/admin/dashboard'),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.account_circle, size: 28),
            onPressed: () => context.go('/profile'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // High-End Hero Banner
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 20, vertical: isDesktop ? 48 : 32),
              decoration: const BoxDecoration(
                gradient: AppTheme.heroGradient,
                border: Border(bottom: BorderSide(color: AppTheme.glassBorder, width: 1)),
              ),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primaryGold.withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified, color: AppTheme.primaryGold, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'VERIFIED APOSTOLIC & PROPHETIC MENTORSHIPS',
                              style: GoogleFonts.outfit(color: AppTheme.primaryGold, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Empowering Kingdom Disciples Worldwide',
                        style: GoogleFonts.outfit(
                          fontSize: isDesktop ? 40 : 28,
                          fontWeight: FontWeight.extrabold,
                          color: AppTheme.textLight,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Connect with vetted Apostles, Pastors, and Ministry Leaders for transformative cohort programs, 1-on-1 consultations, and live prophetic masterclasses.',
                        style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: isDesktop ? 16 : 14, height: 1.6),
                      ),
                      const SizedBox(height: 28),

                      // Search & Filter Bar
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(color: AppTheme.textLight),
                              decoration: InputDecoration(
                                hintText: 'Search mentorships by title, topic, or minister...',
                                prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGold),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, color: AppTheme.textMuted),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      )
                                    : null,
                              ),
                              onChanged: (val) {
                                setState(() => _searchQuery = val.trim());
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Catalog Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 16, vertical: 32),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter Pills
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('All Programs', null),
                            const SizedBox(width: 10),
                            _buildFilterChip('Cohort Classes', ProgramType.cohortBased),
                            const SizedBox(width: 10),
                            _buildFilterChip('Self-Paced Courses', ProgramType.selfPaced),
                            const SizedBox(width: 10),
                            _buildFilterChip('1-on-1 Mentorship', ProgramType.oneOnOne),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Program Cards Grid
                      programsAsync.when(
                        data: (programs) {
                          final filtered = _selectedType == null
                              ? programs
                              : programs.where((p) => p.programType == _selectedType).toList();

                          if (filtered.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(48),
                                child: Column(
                                  children: [
                                    const Icon(Icons.menu_book, size: 64, color: AppTheme.textMuted),
                                    const SizedBox(height: 16),
                                    Text('No mentorship programs match your filter criteria.', style: GoogleFonts.outfit(fontSize: 18, color: AppTheme.textMuted)),
                                  ],
                                ),
                              ),
                            );
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isDesktop ? 3 : 1,
                              crossAxisSpacing: 24,
                              mainAxisSpacing: 24,
                              childAspectRatio: isDesktop ? 0.85 : 1.15,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              return _buildProgramCard(context, filtered[index]);
                            },
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
                        error: (err, _) => Center(child: Text('Error loading programs: $err')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, ProgramType? type) {
    final isSelected = _selectedType == type;

    return FilterChip(
      selected: isSelected,
      label: Text(label, style: TextStyle(color: isSelected ? Colors.black : AppTheme.textLight, fontWeight: FontWeight.bold, fontSize: 13)),
      backgroundColor: AppTheme.surfaceNavy,
      selectedColor: AppTheme.primaryGold,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? AppTheme.primaryGold : AppTheme.glassBorder)),
      onSelected: (_) => setState(() => _selectedType = type),
    );
  }

  Widget _buildProgramCard(BuildContext context, MentorshipProgram program) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.glassBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.go('/programs/${program.id}'),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceNavy,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
                          ),
                          child: Text(
                            program.programType.displayName,
                            style: const TextStyle(color: AppTheme.primaryGold, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.people, size: 14, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              '${program.enrolledCount}/${program.maxStudents}',
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      program.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(fontSize: 19, fontWeight: FontWeight.bold, color: AppTheme.textLight, height: 1.25),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.stars, color: AppTheme.primaryGold, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          program.mentorName ?? 'Kingdom Mentor',
                          style: GoogleFonts.inter(color: AppTheme.primaryGold, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      program.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13, height: 1.45),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Divider(color: AppTheme.surfaceNavy, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          program.price == 0 ? 'FREE' : '\$${program.price.toStringAsFixed(2)}',
                          style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.extrabold, color: AppTheme.textLight),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGold,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => context.go('/programs/${program.id}'),
                          child: const Text('View Program', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
