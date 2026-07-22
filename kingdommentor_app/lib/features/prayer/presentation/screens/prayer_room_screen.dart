import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_request.dart';
import 'package:kingdommentor_app/features/prayer/providers/prayer_provider.dart';
import 'package:kingdommentor_app/features/prayer/presentation/screens/submit_prayer_modal.dart';
import 'package:go_router/go_router.dart';

class PrayerRoomScreen extends ConsumerStatefulWidget {
  const PrayerRoomScreen({super.key});

  @override
  ConsumerState<PrayerRoomScreen> createState() => _PrayerRoomScreenState();
}

class _PrayerRoomScreenState extends ConsumerState<PrayerRoomScreen> {
  PrayerCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final streamAsync = ref.watch(prayerAltarStreamProvider(_selectedCategory));
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kingdom Prayer Altar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.volunteer_activism),
        label: Text('Submit Prayer Request', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const SubmitPrayerModal(),
          );
        },
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isDesktop ? 32 : 16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The Global Prayer Altar',
                          style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.textLight),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Stand in intercessory agreement with believers worldwide. Submit requests or praise testimonies.',
                          style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        selected: _selectedCategory == null,
                        label: const Text('All Categories'),
                        selectedColor: AppTheme.primaryGold,
                        backgroundColor: AppTheme.surfaceNavy,
                        labelStyle: TextStyle(color: _selectedCategory == null ? Colors.black : AppTheme.textLight, fontWeight: FontWeight.bold),
                        onSelected: (_) => setState(() => _selectedCategory = null),
                      ),
                      const SizedBox(width: 8),
                      ...PrayerCategory.values.map((cat) {
                        final isSel = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: isSel,
                            label: Text(cat.displayName),
                            selectedColor: AppTheme.primaryGold,
                            backgroundColor: AppTheme.surfaceNavy,
                            labelStyle: TextStyle(color: isSel ? Colors.black : AppTheme.textLight, fontWeight: FontWeight.bold),
                            onSelected: (val) => setState(() => _selectedCategory = val ? cat : null),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Altar Feed
                streamAsync.when(
                  data: (requests) {
                    if (requests.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(48),
                        decoration: BoxDecoration(
                          color: AppTheme.cardNavy,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(Icons.auto_awesome, size: 64, color: AppTheme.primaryGold),
                              const SizedBox(height: 16),
                              Text('The Prayer Altar is Quiet', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                              const SizedBox(height: 8),
                              Text('Be the first to submit a prayer request or praise testimony!', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final isPraise = req.requestKind == RequestKind.praiseReport;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardNavy,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isPraise ? AppTheme.successGreen.withOpacity(0.4) : AppTheme.glassBorder,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6)),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isPraise ? AppTheme.successGreen.withOpacity(0.15) : AppTheme.surfaceNavy,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: isPraise ? AppTheme.successGreen : AppTheme.glassBorder),
                                          ),
                                          child: Text(
                                            isPraise ? 'PRAISE TESTIMONY' : req.category.displayName,
                                            style: TextStyle(
                                              color: isPraise ? AppTheme.successGreen : AppTheme.primaryGold,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (req.isAnonymous) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppTheme.surfaceNavy,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text('ANONYMOUS', style: TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(req.createdAt.toIso8601String().split('T')[0], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(req.title, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                                const SizedBox(height: 8),
                                Text(req.content, style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.55, fontSize: 14)),
                                const Divider(height: 28, color: AppTheme.surfaceNavy),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.volunteer_activism, size: 18, color: AppTheme.primaryGold),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${req.intercessorCount} Standing in Agreement',
                                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textLight),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.surfaceNavy,
                                        foregroundColor: AppTheme.primaryGold,
                                        side: const BorderSide(color: AppTheme.glassBorder),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: () async {
                                        final repo = ref.read(prayerRepositoryProvider);
                                        await repo.clickStandingInPrayer(req.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Amen! You are standing in prayer agreement.'), backgroundColor: AppTheme.successGreen),
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.favorite, size: 16, color: AppTheme.primaryGold),
                                      label: const Text('Pray in Agreement'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
                  error: (err, _) => Center(child: Text('Error loading Altar: $err')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
