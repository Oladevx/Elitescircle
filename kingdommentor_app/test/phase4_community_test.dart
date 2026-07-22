import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/community/models/community_post.dart';

void main() {
  group('Phase 4 Community Unit Tests', () {
    test('PostType Enum Mapping', () {
      expect(PostTypeExtension.fromDbString('discussion'), PostType.discussion);
      expect(PostTypeExtension.fromDbString('prayer_request'), PostType.prayerRequest);
      expect(PostTypeExtension.fromDbString('testimony'), PostType.testimony);
      expect(PostTypeExtension.fromDbString('announcement'), PostType.announcement);
      expect(PostTypeExtension.fromDbString('file_share'), PostType.fileShare);
    });

    test('CommunityPost JSON parsing', () {
      final json = {
        'id': '44444444-4444-4444-4444-444444444444',
        'program_id': '22222222-2222-2222-2222-222222222222',
        'author_id': '11111111-1111-1111-1111-111111111111',
        'post_type': 'prayer_request',
        'title': 'Prayer for Ministry Expansion in Kenya',
        'content': 'Brethren, please join us in intercession...',
        'file_url': null,
        'is_pinned': true,
        'likes_count': 12,
        'comments_count': 5,
        'created_at': '2026-01-01T00:00:00.000Z',
      };

      final post = CommunityPost.fromJson(json);
      expect(post.postType, PostType.prayerRequest);
      expect(post.isPinned, true);
      expect(post.commentsCount, 5);
    });
  });
}
