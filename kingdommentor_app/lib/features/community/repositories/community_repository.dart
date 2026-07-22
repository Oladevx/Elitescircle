import 'package:kingdommentor_app/features/community/models/community_post.dart';
import 'package:kingdommentor_app/features/community/models/community_comment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CommunityRepository {
  final SupabaseClient _supabase;

  CommunityRepository(this._supabase);

  // Fetch Community Posts Realtime Stream
  Stream<List<CommunityPost>> streamCommunityPosts(String programId) {
    return _supabase
        .from('community_posts')
        .stream(primaryKey: ['id'])
        .eq('program_id', programId)
        .order('is_pinned', ascending: false)
        .order('created_at', ascending: false)
        .map((data) => data.map((e) => CommunityPost.fromJson(e)).toList());
  }

  // Create Post
  Future<void> createPost({
    required String programId,
    required String authorId,
    required String title,
    required String content,
    required PostType postType,
    String? fileUrl,
  }) async {
    await _supabase.from('community_posts').insert({
      'program_id': programId,
      'author_id': authorId,
      'title': title,
      'content': content,
      'post_type': postType.toDbString(),
      'file_url': fileUrl,
    });
  }

  // Fetch Comments for Post
  Stream<List<CommunityComment>> streamComments(String postId) {
    return _supabase
        .from('community_comments')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .order('created_at', ascending: true)
        .map((data) => data.map((e) => CommunityComment.fromJson(e)).toList());
  }

  // Add Comment
  Future<void> addComment({required String postId, required String authorId, required String content}) async {
    await _supabase.from('community_comments').insert({
      'post_id': postId,
      'author_id': authorId,
      'content': content,
    });
  }

  // Pin/Unpin Post (RPC)
  Future<void> togglePinPost(String postId, bool isPinned) async {
    await _supabase.rpc('pin_community_post', params: {
      'p_post_id': postId,
      'p_pinned': isPinned,
    });
  }

  // Delete Post
  Future<void> deletePost(String postId) async {
    await _supabase.from('community_posts').delete().eq('id', postId);
  }
}
