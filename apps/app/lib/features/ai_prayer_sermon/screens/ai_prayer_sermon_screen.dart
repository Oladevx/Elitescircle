import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/ai_prayer_sermon/models/prayer_suggestion.dart';
import 'package:elites_circle_app/features/ai_prayer_sermon/repositories/ai_prayer_sermon_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// Premium 2026 AI Prayer Points & Sermon Search Assistant.
class AiPrayerSermonScreen extends StatefulWidget {
  const AiPrayerSermonScreen({super.key});

  @override
  State<AiPrayerSermonScreen> createState() => _AiPrayerSermonScreenState();
}

class _AiPrayerSermonScreenState extends State<AiPrayerSermonScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _topicController = TextEditingController();
  final _searchController = TextEditingController();

  bool _isGenerating = false;
  bool _isSearching = false;

  PrayerSuggestion? _prayerResult;
  List<SermonSearchResult>? _sermonResults;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _topicController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _generatePrayerPoints() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) return;

    setState(() => _isGenerating = true);

    try {
      final repo = AiPrayerSermonRepository();
      final res = await repo.generatePrayerPoints(topic);
      if (mounted) setState(() => _prayerResult = res);
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: e.toString().replaceAll('Exception: ', ''), type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _searchSermons() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);

    try {
      final repo = AiPrayerSermonRepository();
      final res = await repo.searchSermons(query);
      if (mounted) setState(() => _sermonResults = res);
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: e.toString().replaceAll('Exception: ', ''), type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(gradient: AppGradients.royalPurple, borderRadius: BorderRadius.circular(7)),
              child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 15),
            ),
            const SizedBox(width: 10),
            Text('AI Prayer & Sermon Engine', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16)),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primary,
          labelColor: primary,
          unselectedLabelColor: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 12),
          tabs: const [
            Tab(text: 'Scriptural Prayer Generator', icon: Icon(Icons.volunteer_activism_rounded, size: 18)),
            Tab(text: 'Sermon Vector Search', icon: Icon(Icons.travel_explore_rounded, size: 18)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Prayer Generator
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Generate Contextual Prayer Points',
                  style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800,
                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 4),
                Text('Powered by RAG over biblical concordances and leadership themes.',
                  style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ECTextField(
                        controller: _topicController,
                        hint: 'e.g. Breakthrough in Market Expansion',
                        onFieldSubmitted: (_) => _generatePrayerPoints(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ECButton(
                      label: 'Generate',
                      icon: Icons.bolt_rounded,
                      isLoading: _isGenerating,
                      onPressed: _generatePrayerPoints,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                if (_prayerResult != null) ...[
                  if (_prayerResult!.suggestedScriptures.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          const Color(0xFFB45309).withValues(alpha: isDark ? 0.15 : 0.06),
                          const Color(0xFFD97706).withValues(alpha: isDark ? 0.08 : 0.03),
                        ]),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.menu_book_rounded, color: Color(0xFFD97706), size: 18),
                              const SizedBox(width: 8),
                              Text('Anchor Scripture: ${_prayerResult!.suggestedScriptures.first.reference}',
                                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(_prayerResult!.suggestedScriptures.first.text,
                            style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),

                  ...List.generate(_prayerResult!.prayerPoints.length, (i) {
                    final point = _prayerResult!.prayerPoints[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24, height: 24,
                            decoration: BoxDecoration(color: primary.withValues(alpha: 0.15), shape: BoxShape.circle),
                            child: Center(child: Text('${i + 1}', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: primary))),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(point, style: GoogleFonts.inter(fontSize: 13, height: 1.5,
                              color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),

          // Tab 2: Sermon Vector Search
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sermon Outline Vector Search',
                  style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800,
                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 4),
                Text('Semantic search across verified leadership sermon transcripts.',
                  style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ECTextField(
                        controller: _searchController,
                        hint: 'e.g. Covenant Stewardship in Business',
                        onFieldSubmitted: (_) => _searchSermons(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ECButton(
                      label: 'Search',
                      icon: Icons.search_rounded,
                      isLoading: _isSearching,
                      onPressed: _searchSermons,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                if (_sermonResults != null) ...[
                  ..._sermonResults!.map((s) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.title, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Text(s.transcriptChunk, style: GoogleFonts.inter(fontSize: 12, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      ],
                    ),
                  )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
