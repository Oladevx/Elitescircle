import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/community/models/discussion_post.dart';
import 'package:kingdom_mentor_app/features/community/providers/community_providers.dart';
import 'package:kingdom_mentor_app/features/community/screens/post_detail_screen.dart';
import 'package:kingdom_mentor_app/features/community/widgets/create_post_modal.dart';
import 'package:kingdom_mentor_app/features/moderation/repositories/moderation_repository.dart';
import 'package:kingdom_mentor_app/features/moderation/widgets/report_dialog.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';

class CommunityFeedScreen extends ConsumerStatefulWidget {
  const CommunityFeedScreen({
    this.mentorshipId = 'demo-mentorship-id',
    this.canWrite = true,
    super.key,
  });

  final String mentorshipId;
  final bool canWrite;

  @override
  ConsumerState<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends ConsumerState<CommunityFeedScreen> {
  String _selectedFilter = 'all';

  void _openCreatePostModal(BuildContext context, String userRole) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (context) => CreatePostModal(
        mentorshipId: widget.mentorshipId,
        userRole: userRole,
        canWrite: widget.canWrite,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(communityFeedStreamProvider(widget.mentorshipId));
    final authState = ref.watch(authStateNotifierProvider);
    final userRole = authState is Authenticated ? authState.role : 'student';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Executive Community Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(communityFeedStreamProvider(widget.mentorshipId)),
          ),
        ],
      ),
      floatingActionButton: widget.canWrite
          ? FloatingActionButton.extended(
              onPressed: () => _openCreatePostModal(context, userRole),
              icon: const Icon(Icons.create_rounded),
              label: const Text('New Post'),
            )
          : null,
      body: Column(
        children: [
          // Departed student banner if read-only
          if (!widget.canWrite)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              color: Colors.amber.shade100,
              child: Row(
                children: [
                  Icon(Icons.history_rounded, color: Colors.amber.shade900),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Read-Only History Access: You can view historical discussions from your enrollment period.',
                      style: TextStyle(
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Category Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Posts'),
                  selected: _selectedFilter == 'all',
                  onSelected: (sel) => setState(() => _selectedFilter = 'all'),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilterChip(
                  label: const Text('📢 Announcements'),
                  selected: _selectedFilter == 'announcement',
                  onSelected: (sel) => setState(() => _selectedFilter = 'announcement'),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilterChip(
                  label: const Text('💬 Discussions'),
                  selected: _selectedFilter == 'discussion',
                  onSelected: (sel) => setState(() => _selectedFilter = 'discussion'),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilterChip(
                  label: const Text('🙌 Testimonies'),
                  selected: _selectedFilter == 'testimony',
                  onSelected: (sel) => setState(() => _selectedFilter = 'testimony'),
                ),
              ],
            ),
          ),

          // Main Realtime Post Stream
          Expanded(
            child: feedAsync.when(
              data: (posts) {
                final filtered = _selectedFilter == 'all'
                    ? posts
                    : posts.where((p) => p.type == _selectedFilter).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.forum_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No community posts yet',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text('Be the first to start a conversation!'),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final post = filtered[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: post.isAnnouncement
                              ? Colors.amber.shade400
                              : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                          width: post.isAnnouncement ? 1.5 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PostDetailScreen(
                                post: post,
                                canWrite: widget.canWrite,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: post.isAnnouncement
                                        ? Colors.amber.shade100
                                        : Theme.of(context).colorScheme.primaryContainer,
                                    child: Text(
                                      post.authorName.isNotEmpty
                                          ? post.authorName[0].toUpperCase()
                                          : 'U',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: post.isAnnouncement
                                            ? Colors.amber.shade900
                                            : Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          post.authorName,
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Text(
                                          '${post.createdAt.hour}:${post.createdAt.minute.toString().padLeft(2, '0')}',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.6),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: post.isAnnouncement
                                          ? Colors.amber.shade100
                                          : post.isTestimony
                                              ? Colors.green.shade100
                                              : Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      post.type.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: post.isAnnouncement
                                            ? Colors.amber.shade900
                                            : post.isTestimony
                                                ? Colors.green.shade900
                                                : Colors.blue.shade900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                                    onSelected: (val) async {
                                      if (val == 'report') {
                                        showDialog(
                                          context: context,
                                          builder: (_) => ReportDialog(
                                            targetType: 'discussion',
                                            targetId: post.id,
                                          ),
                                        );
                                      } else if (val == 'pin' || val == 'unpin' || val == 'delete') {
                                        final repo = ModerationRepository();
                                        await repo.moderatePost(postId: post.id, action: val);
                                        ref.invalidate(communityFeedStreamProvider(widget.mentorshipId));
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'report',
                                        child: Row(
                                          children: [
                                            Icon(Icons.flag_outlined, size: 18, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text('Report Post'),
                                          ],
                                        ),
                                      ),
                                      if (userRole == 'mentor' || userRole == 'admin') ...[
                                        const PopupMenuItem(
                                          value: 'pin',
                                          child: Row(
                                            children: [
                                              Icon(Icons.push_pin_outlined, size: 18),
                                              SizedBox(width: 8),
                                              Text('Pin Post'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                              SizedBox(width: 8),
                                              Text('Delete Post', style: TextStyle(color: Colors.red)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                post.body,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${post.commentCount} Comments',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text('Error loading feed: $err'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
