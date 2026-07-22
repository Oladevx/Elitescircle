import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/community/models/community_post.dart';
import 'package:kingdommentor_app/features/community/models/community_comment.dart';
import 'package:kingdommentor_app/features/community/repositories/community_repository.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(ref.watch(supabaseClientProvider));
});

final communityPostsStreamProvider = StreamProvider.family<List<CommunityPost>, String>((ref, programId) {
  return ref.watch(communityRepositoryProvider).streamCommunityPosts(programId);
});

final postCommentsStreamProvider = StreamProvider.family<List<CommunityComment>, String>((ref, postId) {
  return ref.watch(communityRepositoryProvider).streamComments(postId);
});
