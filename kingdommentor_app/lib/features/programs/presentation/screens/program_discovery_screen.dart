import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/shimmer_loading.dart';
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
        title: Text('Discipleship Programs', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.textLight)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryGold),
            tooltip: 'Create Program',
            onPressed: () => context.go('/programs/create'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero banner
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 64 : 20,
                vertical: isDesktop ? 44 : 28,
              ),
              decoration: const BoxDecoration(
                gradient: AppTheme.heroGradient,
                border: Border(bottom: BorderSide(color: AppTheme.glassBorder)),
              ),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGold.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primaryGold.withOpacity(0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified, color: AppTheme.primaryGold, size: 14),
                            const SizedBox(width: 7),
                            Text('VERIFIED APOSTOLIC & PROPHETIC MENTORSHIPS',
                                style: GoogleFonts.outfit(color: AppTheme.primaryGold, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Empowering\nKingdom Disciples',
                        style: GoogleFonts.outfit(
                          fontSize: isDesktop ? 42 : 30,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textLight,
                          height: 1.1,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Discover mentorship programs led by verified Apostles, Pastors, and Ministry Leaders.',
                        style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: isDesktop ? 15 : 13, height: 1.6),
                      ),
                      const SizedBox(height: 24),

                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.cardNavy,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.glassBorderBright),
                          boxShadow: AppTheme.softGlow,
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(color: AppTheme.textLight),
                          decoration: InputDecoration(
                            hintText: 'Search programs by title, topic, or minister...',
                            prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGold),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                              icon: const Icon(Icons.close, color: AppTheme.textMuted, size: 18),
                              onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); },
                            )
                                : null,
                          ),
                          onChanged: (v) => setState(() => _searchQuery = v.trim()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Catalog
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 16, vertical: 32),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter pills
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('All Programs', null),
                            const SizedBox(width: 8),
                            _buildFilterChip('Free', ProgramType.free),
                            const SizedBox(width: 8),
                            _buildFilterChip('Paid One-Time', ProgramType.paidOneTime),
                            const SizedBox(width: 8),
                            _buildFilterChip('Paid Monthly', ProgramType.paidMonthly),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      programsAsync.when(
                        data: (programs) {
                          final filtered = _selectedType == null
                              ? programs
                              : programs.where((p) => p.programType == _selectedType).toList();

                          if (filtered.isEmpty) {
                            return RichEmptyState(
                              icon: Icons.menu_book,
                              title: _searchQuery.isNotEmpty
                                  ? 'No programs match "$_searchQuery"'
                                  : 'No Programs Yet',
                              subtitle: 'Be the first to launch a discipleship program on ElitesCircle, or check back soon as mentors onboard.',
                              ctaLabel: 'Create a Program',
                              onCta: () => context.go('/programs/create'),
                            );
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isDesktop ? 3 : 1,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: isDesktop ? 0.88 : 1.2,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) => _ProgramCard(program: filtered[index]),
                          );
                        },
                        loading: () => GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isDesktop ? 3 : 1,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: isDesktop ? 0.88 : 1.2,
                          ),
                          itemCount: isDesktop ? 6 : 3,
                          itemBuilder: (_, __) => const ShimmerProgramCard(),
                        ),
                        error: (err, _) => RichEmptyState(
                          icon: Icons.wifi_off,
                          iconColor: AppTheme.errorRed,
                          title: 'Connection Error',
                          subtitle: 'Could not load programs. Please check your connection and try again.',
                          ctaLabel: 'Retry',
                          onCta: () => ref.invalidate(publishedProgramsProvider),
                        ),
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      child: FilterChip(
        selected: isSelected,
        label: Text(label,
            style: GoogleFonts.outfit(
              color: isSelected ? Colors.black : AppTheme.textLight,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            )),
        backgroundColor: AppTheme.surfaceNavy,
        selectedColor: AppTheme.primaryGold,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isSelected ? AppTheme.primaryGold : AppTheme.glassBorder),
        ),
        onSelected: (_) => setState(() => _selectedType = type),
      ),
    );
  }
}

// ─── Program card with hover effect ──────────────────────────────────────────
class _ProgramCard extends StatefulWidget {
  final MentorshipProgram program;
  const _ProgramCard({required this.program});

  @override
  State<_ProgramCard> createState() => _ProgramCardState();
}

class _ProgramCardState extends State<_ProgramCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go('/programs/${widget.program.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _hovered ? (Matrix4.identity()..translate(0.0, -4.0)) : Matrix4.identity(),
          decoration: BoxDecoration(
            gradient: _hovered ? AppTheme.cardGradient : null,
            color: _hovered ? null : AppTheme.cardNavy,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered ? AppTheme.glassBorderBright : AppTheme.glassBorder,
              width: _hovered ? 1.5 : 1.2,
            ),
            boxShadow: _hovered ? AppTheme.cardShadow : AppTheme.softGlow,
          ),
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
                            gradient: LinearGradient(
                              colors: [AppTheme.primaryGold.withOpacity(0.15), AppTheme.primaryGold.withOpacity(0.05)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
                          ),
                          child: Text(
                            widget.program.programType.displayName,
                            style: const TextStyle(color: AppTheme.primaryGold, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Row(children: [
                          const Icon(Icons.people, size: 13, color: AppTheme.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.program.enrolledCount}/${widget.program.maxStudents}',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                        ]),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.program.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textLight, height: 1.25),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.stars, color: AppTheme.primaryGold, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        widget.program.mentorName ?? 'Kingdom Mentor',
                        style: GoogleFonts.inter(color: AppTheme.primaryGold, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text(
                      widget.program.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13, height: 1.5),
                    ),
                  ],
                ),
                Column(children: [
                  Divider(color: AppTheme.glassBorder.withOpacity(0.5), height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.program.price == 0 ? 'FREE' : '\$${widget.program.price.toStringAsFixed(2)}',
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textLight),
                      ),
                      Container(
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _hovered ? AppTheme.goldGlow : [],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => context.go('/programs/${widget.program.id}'),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Center(
                                child: Text('View', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
