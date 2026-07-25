import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/ai_prayer_sermon/models/prayer_suggestion.dart';
import 'package:kingdom_mentor_app/features/ai_prayer_sermon/repositories/ai_prayer_sermon_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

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
    final q = _searchController.text.trim();
    if (q.isEmpty) return;

    setState(() => _isSearching = true);

    try {
      final repo = AiPrayerSermonRepository();
      final res = await repo.searchSermons(q);
      if (mounted) setState(() => _sermonResults = res);
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Sermon search failed: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Prayer Assistant & Sermon Search'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'AI Prayer Assistant', icon: Icon(Icons.volunteer_activism_rounded)),
            Tab(text: 'Sermon Search', icon: Icon(Icons.saved_search_rounded)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: AI Prayer Assistant
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: Colors.purple, size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Scripture & Prayer Point Generator',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text('Generate biblically aligned prayer points & verse suggestions for your spiritual walk.'),
                const SizedBox(height: AppSpacing.lg),

                ECTextField(
                  controller: _topicController,
                  label: 'Prayer Topic / Need',
                  hint: 'e.g., Executive peace, financial stewardship, family alignment...',
                ),
                const SizedBox(height: AppSpacing.md),

                ECButton(
                  label: 'Generate Prayer Points & Verses',
                  isLoading: _isGenerating,
                  onPressed: _generatePrayerPoints,
                ),
                const SizedBox(height: AppSpacing.xl),

                if (_prayerResult != null) ...[
                  // HARD-CODED STRUCTURAL MANDATORY DISCLAIMER CARD (Red Badge)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: Colors.red.shade300, width: 1.5),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.gavel_rounded, color: Colors.red, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _prayerResult!.disclaimer,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Suggested Scripture Verses:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ..._prayerResult!.suggestedScriptures.map((v) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade50,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(v.reference, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                                  const SizedBox(height: 4),
                                  Text('"${v.text}"', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: AppSpacing.md),

                          Text(
                            'Guided Prayer Points:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ..._prayerResult!.prayerPoints.map((p) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.arrow_right_rounded, color: Colors.purple),
                                  Expanded(child: Text(p)),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Tab 2: Entitlement-Scoped Sermon Search
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.library_books_rounded, color: Colors.blue, size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Sermon Library Semantic Search',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text('Search across your entitled sermon library (purchases & cohort enrollments).'),
                const SizedBox(height: AppSpacing.lg),

                ECTextField(
                  controller: _searchController,
                  label: 'Search Sermon Transcripts',
                  hint: 'e.g., anxiety, financial wealth, spiritual warfare...',
                ),
                const SizedBox(height: AppSpacing.md),

                ECButton(
                  label: 'Search Accessible Sermons',
                  isLoading: _isSearching,
                  onPressed: _searchSermons,
                ),
                const SizedBox(height: AppSpacing.xl),

                if (_sermonResults != null) ...[
                  if (_sermonResults!.isEmpty)
                    const Text('No entitled sermons matched your search.')
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _sermonResults!.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final s = _sermonResults![index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.play_circle_fill_rounded, color: Colors.purple, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        s.title,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: Colors.green.shade200),
                                      ),
                                      child: const Text('ENTITLED', style: TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                SelectableText(
                                  '"${s.transcriptChunk}"',
                                  style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
