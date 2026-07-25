import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/features/community/models/community_comment.dart';
import 'package:kingdom_mentor_app/features/community/models/discussion_post.dart';
import 'package:kingdom_mentor_app/features/community/repositories/community_repository.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository();
});

final communityFeedStreamProvider =
    StreamProvider.family<List<DiscussionPost>, String>((ref, mentorshipId) {
  final repo = ref.watch(communityRepositoryProvider);
  return repo.subscribeToFeed(mentorshipId);
});

final commentsProvider =
    FutureProvider.family<List<CommunityComment>, String>((ref, postId) async {
  final repo = ref.watch(communityRepositoryProvider);
  return repo.fetchComments(postId);
});
