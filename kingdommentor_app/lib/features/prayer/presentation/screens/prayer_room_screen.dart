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
        icon: const Icon(Icons.front_hand),
        label: const Text('Submit Request'),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const SubmitPrayerModal(),
          );
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('The Prayer Altar', style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Stand in intercessory agreement with believers around the globe. Submit your requests or praise reports.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 20),

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        selected: _selectedCategory == null,
                        label: const Text('All Categories'),
                        onSelected: (_) => setState(() => _selectedCategory = null),
                      ),
                      const SizedBox(width: 8),
                      ...PrayerCategory.values.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: _selectedCategory == cat,
                            label: Text(cat.displayName),
                            onSelected: (val) => setState(() => _selectedCategory = val ? cat : null),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Altar Feed
                streamAsync.when(
                  data: (requests) {
                    if (requests.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(48),
                          child: Column(
                            children: [
                              const Icon(Icons.auto_awesome, size: 64, color: AppTheme.textMuted),
                              const SizedBox(height: 16),
                              Text('The Prayer Altar is quiet.', style: GoogleFonts.outfit(fontSize: 20, color: AppTheme.textMuted)),
                              const SizedBox(height: 8),
                              const Text('Be the first to submit a prayer request or praise testimony!'),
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

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Chip(
                                          backgroundColor: isPraise ? AppTheme.successGreen.withOpacity(0.2) : AppTheme.surfaceNavy,
                                          label: Text(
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
                                          const Chip(
                                            backgroundColor: AppTheme.cardNavy,
                                            label: Text('ANONYMOUS', style: TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(req.createdAt.toIso8601String().split('T')[0], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(req.title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                                const SizedBox(height: 6),
                                Text(req.content, style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5)),
                                const Divider(height: 24, color: Colors.white10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.front_hand, size: 16, color: AppTheme.primaryGold),
                                        const SizedBox(width: 6),
                                        Text('${req.intercessorCount} Standing in Agreement', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceNavy, foregroundColor: AppTheme.primaryGold),
                                      onPressed: () async {
                                        final repo = ref.read(prayerRepositoryProvider);
                                        await repo.clickStandingInPrayer(req.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Amen! You are standing in agreement.'), backgroundColor: AppTheme.successGreen),
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.favorite, size: 16),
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
                  loading: () => const Center(child: CircularProgressIndicator()),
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
