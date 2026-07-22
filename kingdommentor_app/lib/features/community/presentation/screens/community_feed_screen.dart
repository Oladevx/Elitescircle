import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/shimmer_loading.dart';
import 'package:kingdommentor_app/features/community/models/community_post.dart';
import 'package:kingdommentor_app/features/community/providers/community_provider.dart';
import 'package:kingdommentor_app/features/community/presentation/screens/create_post_modal.dart';
import 'package:go_router/go_router.dart';

class CommunityFeedScreen extends ConsumerWidget {
  final String programId;

  const CommunityFeedScreen({super.key, required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(communityPostsStreamProvider(programId));
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cohort Community Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment, color: AppTheme.primaryGold),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => CreatePostModal(programId: programId),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.edit),
        label: const Text('New Post'),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => CreatePostModal(programId: programId),
          );
        },
      ),
      body: postsAsync.when(
        data: (posts) {
          if (posts.isEmpty) {
            return RichEmptyState(
              icon: Icons.forum_outlined,
              title: 'Start the Conversation!',
              subtitle: 'Be the first disciple or mentor to share an encouragement, question, or announcement in this cohort community.',
              ctaLabel: 'Post Something',
              onCta: () => showDialog(
                context: context,
                builder: (_) => CreatePostModal(programId: programId),
              ),
            );
          }

          return Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: isDesktop ? 800 : 500),
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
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
                                    backgroundColor: AppTheme.surfaceNavy,
                                    label: Text(post.postType.displayName, style: const TextStyle(color: AppTheme.primaryGold, fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                  if (post.isPinned) ...[
                                    const SizedBox(width: 8),
                                    const Chip(
                                      backgroundColor: AppTheme.primaryGold,
                                      label: Text('PINNED ANNOUNCEMENT', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ],
                              ),
                              Text(post.createdAt.toIso8601String().split('T')[0], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(post.title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                          const SizedBox(height: 6),
                          Text(post.content, style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5)),
                          const Divider(height: 24, color: Colors.white10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${post.commentsCount} Comments', style: const TextStyle(color: AppTheme.primaryGold, fontSize: 13, fontWeight: FontWeight.bold)),
                              TextButton.icon(
                                onPressed: () => context.go('/community/post/${post.id}'),
                                icon: const Icon(Icons.reply, size: 16),
                                label: const Text('View Thread'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
        loading: () => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: List.generate(4, (_) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ShimmerBox(height: 110, borderRadius: 16),
            )),
          ),
        ),
        error: (err, _) => RichEmptyState(
          icon: Icons.wifi_off,
          iconColor: AppTheme.errorRed,
          title: 'Could Not Load Community',
          subtitle: 'Please check your connection and try again.',
        ),
      ),
    );
  }
}
