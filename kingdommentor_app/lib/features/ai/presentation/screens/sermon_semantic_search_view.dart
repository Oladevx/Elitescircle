import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/ai/providers/ai_provider.dart';
import 'package:go_router/go_router.dart';

class SermonSemanticSearchView extends ConsumerStatefulWidget {
  const SermonSemanticSearchView({super.key});

  @override
  ConsumerState<SermonSemanticSearchView> createState() => _SermonSemanticSearchViewState();
}

class _SermonSemanticSearchViewState extends ConsumerState<SermonSemanticSearchView> {
  final _queryController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(sermonVectorSearchProvider(_searchQuery));
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sermon Library Semantic Search'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/ai/chat'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 900 : 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Semantic Vector Search', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Search sermon audio, transcripts, and mentor notes by spiritual concept or natural language questions.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),
                TextField(
                  controller: _queryController,
                  decoration: InputDecoration(
                    labelText: 'Search by concept (e.g. "walking in spiritual authority and faith")',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search, color: AppTheme.primaryGold),
                      onPressed: () {
                        setState(() => _searchQuery = _queryController.text.trim());
                      },
                    ),
                  ),
                  onSubmitted: (val) => setState(() => _searchQuery = val.trim()),
                ),
                const SizedBox(height: 28),

                if (_searchQuery.isNotEmpty) ...[
                  Text('Cosine Similarity Vector Matches', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  searchAsync.when(
                    data: (results) {
                      if (results.isEmpty) {
                        return const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('No vector similarity matches found.')));
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final item = results[index];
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
                                      Text(item.title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                                      Chip(
                                        backgroundColor: AppTheme.surfaceNavy,
                                        label: Text(
                                          '${(item.similarityScore * 100).toStringAsFixed(1)}% Match',
                                          style: const TextStyle(color: AppTheme.successGreen, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(item.excerpt, style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5)),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Vector search error: $err')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
