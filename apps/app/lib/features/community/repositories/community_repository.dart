import 'dart:async';
import 'package:elites_circle_app/features/community/models/community_comment.dart';
import 'package:elites_circle_app/features/community/models/discussion_post.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CommunityRepository {
  CommunityRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  final List<StreamController<List<DiscussionPost>>> _controllers = [];
  final List<RealtimeChannel> _channels = [];

  /// Closes all open feed controllers and removes Realtime channels.
  Future<void> dispose() async {
    for (final c in _controllers) {
      if (!c.isClosed) await c.close();
    }
    _controllers.clear();
    for (final ch in _channels) {
      try {
        await _client.removeChannel(ch);
      } catch (_) {}
    }
    _channels.clear();
  }

  /// Stream of live post updates via Supabase Realtime scoped per mentorshipId
  Stream<List<DiscussionPost>> subscribeToFeed(String mentorshipId) {
    final controller = StreamController<List<DiscussionPost>>();
    _controllers.add(controller);
    final List<DiscussionPost> currentPosts = [];

    // Fetch initial posts from Supabase database
    _fetchInitialPosts(mentorshipId).then((posts) {
      currentPosts.addAll(posts);
      controller.add(List.from(currentPosts));
    }).catchError((Object e) {
      controller.addError(e);
    });

    // Subscribe to Supabase Realtime Broadcast Channel scoped per mentorship_id
    RealtimeChannel? channel;
    try {
      channel = _client.channel('public:discussions:mentorship_id=$mentorshipId');

      channel.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'discussions',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'mentorship_id',
          value: mentorshipId,
        ),
        callback: (payload) {
          final newPost = DiscussionPost.fromJson(payload.newRecord);
          currentPosts.insert(0, newPost);
          controller.add(List.from(currentPosts));
        },
      );

      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'discussions',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'mentorship_id',
          value: mentorshipId,
        ),
        callback: (payload) {
          final updatedPost = DiscussionPost.fromJson(payload.newRecord);
          final index = currentPosts.indexWhere((p) => p.id == updatedPost.id);
          if (index != -1) {
            if (updatedPost.deletedAt != null) {
              currentPosts.removeAt(index);
            } else {
              currentPosts[index] = updatedPost;
            }
            controller.add(List.from(currentPosts));
          }
        },
      );

      channel!.subscribe();
      _channels.add(channel!);
    } catch (_) {}

    final chan = channel;
    controller.onCancel = () async {
      try {
        if (chan != null) await _client.removeChannel(chan);
      } catch (_) {}
      if (chan != null) _channels.remove(chan);
      if (!controller.isClosed) await controller.close();
      _controllers.remove(controller);
    };

    return controller.stream;
  }

  Future<List<DiscussionPost>> _fetchInitialPosts(String mentorshipId) async {
    final response = await _client
        .from('discussions')
        .select('*')
        .eq('mentorship_id', mentorshipId)
        .filter('deleted_at', 'is', null)
        .order('created_at', ascending: false);

    return (response as List).map((json) => DiscussionPost.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<DiscussionPost> createDiscussion({
    required String mentorshipId,
    required String type,
    required String body,
    required String userRole,
  }) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;
    final userName = (user.userMetadata?['display_name'] as String?) ?? 'Community Member';

    if (type == 'announcement' && userRole != 'mentor' && userRole != 'admin') {
      throw Exception('Unauthorized: Only mentors can publish announcements.');
    }

    final response = await _client.from('discussions').insert({
      'mentorship_id': mentorshipId,
      'author_id': userId,
      'type': type,
      'body': body,
    }).select().single();

    return DiscussionPost.fromJson(response);
  }

  Future<List<CommunityComment>> fetchComments(String postId) async {
    final response = await _client
        .from('comments')
        .select('*')
        .eq('post_id', postId)
        .order('created_at', ascending: true);

    return (response as List).map((json) => CommunityComment.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<CommunityComment> createComment({
    required String postId,
    required String body,
  }) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;
    final userName = (user.userMetadata?['display_name'] as String?) ?? 'Member';

    final response = await _client.from('comments').insert({
      'post_id': postId,
      'author_id': userId,
      'body': body,
    }).select().single();

    return CommunityComment.fromJson(response);
  }
}
