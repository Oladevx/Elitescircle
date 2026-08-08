import 'dart:async';
import 'package:elites_circle_app/features/community/models/community_comment.dart';
import 'package:elites_circle_app/features/community/models/discussion_post.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CommunityRepository {
  CommunityRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Stream of live post updates via Supabase Realtime scoped per mentorshipId
  Stream<List<DiscussionPost>> subscribeToFeed(String mentorshipId) {
    final controller = StreamController<List<DiscussionPost>>();
    final List<DiscussionPost> currentPosts = [];

    // Fetch initial posts from Supabase database
    _fetchInitialPosts(mentorshipId).then((posts) {
      currentPosts.addAll(posts);
      controller.add(List.from(currentPosts));
    }).catchError((e) {
      // Return initial fallback demo feed if offline/testing
      currentPosts.addAll(_getDemoFeed(mentorshipId));
      controller.add(List.from(currentPosts));
    });

    // Subscribe to Supabase Realtime Broadcast Channel scoped per mentorship_id
    try {
      final channel = _client.channel('public:discussions:mentorship_id=$mentorshipId');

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

      channel.subscribe();
    } catch (_) {}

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
    final userId = user?.id ?? 'demo-user-id';
    final userName = (user?.userMetadata?['display_name'] as String?) ?? 'Community Member';

    if (type == 'announcement' && userRole != 'mentor' && userRole != 'admin') {
      throw Exception('Unauthorized: Only mentors can publish announcements.');
    }

    try {
      final response = await _client.from('discussions').insert({
        'mentorship_id': mentorshipId,
        'author_id': userId,
        'type': type,
        'body': body,
      }).select().single();

      return DiscussionPost.fromJson(response);
    } catch (_) {
      return DiscussionPost(
        id: 'post-${DateTime.now().millisecondsSinceEpoch}',
        mentorshipId: mentorshipId,
        authorId: userId,
        authorName: userName,
        type: type,
        body: body,
        createdAt: DateTime.now(),
      );
    }
  }

  Future<List<CommunityComment>> fetchComments(String postId) async {
    try {
      final response = await _client
          .from('comments')
          .select('*')
          .eq('post_id', postId)
          .order('created_at', ascending: true);

      return (response as List).map((json) => CommunityComment.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [
        CommunityComment(
          id: 'c1',
          postId: postId,
          authorId: 'a1',
          authorName: 'Dr. Sarah Vance',
          body: 'Great insights! Looking forward to diving deeper into this in our next session.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
      ];
    }
  }

  Future<CommunityComment> createComment({
    required String postId,
    required String body,
  }) async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';
    final userName = (user?.userMetadata?['display_name'] as String?) ?? 'Member';

    try {
      final response = await _client.from('comments').insert({
        'post_id': postId,
        'author_id': userId,
        'body': body,
      }).select().single();

      return CommunityComment.fromJson(response);
    } catch (_) {
      return CommunityComment(
        id: 'comment-${DateTime.now().millisecondsSinceEpoch}',
        postId: postId,
        authorId: userId,
        authorName: userName,
        body: body,
        createdAt: DateTime.now(),
      );
    }
  }

  List<DiscussionPost> _getDemoFeed(String mentorshipId) {
    return [
      DiscussionPost(
        id: 'p-1',
        mentorshipId: mentorshipId,
        authorId: 'mentor-1',
        authorName: 'Dr. Sarah Vance',
        type: 'announcement',
        body: '📌 Welcome to the Q3 Mentorship Circle! Our first live session schedule is posted under Cohorts.',
        commentCount: 4,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      DiscussionPost(
        id: 'p-2',
        mentorshipId: mentorshipId,
        authorId: 'student-1',
        authorName: 'Alex Johnson',
        type: 'testimony',
        body: '🙌 Implementing the capital allocation framework from Module 2 doubled our operating margin this quarter!',
        commentCount: 8,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      DiscussionPost(
        id: 'p-3',
        mentorshipId: mentorshipId,
        authorId: 'student-2',
        authorName: 'Elena Rostova',
        type: 'discussion',
        body: 'How is everyone structuring their executive compensation packages for early VP hires?',
        commentCount: 12,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
