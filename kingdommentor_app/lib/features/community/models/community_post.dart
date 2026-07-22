enum PostType { discussion, prayerRequest, testimony, announcement, fileShare }

extension PostTypeExtension on PostType {
  String toDbString() {
    switch (this) {
      case PostType.discussion:
        return 'discussion';
      case PostType.prayerRequest:
        return 'prayer_request';
      case PostType.testimony:
        return 'testimony';
      case PostType.announcement:
        return 'announcement';
      case PostType.fileShare:
        return 'file_share';
    }
  }

  static PostType fromDbString(String str) {
    switch (str.toLowerCase()) {
      case 'prayer_request':
        return PostType.prayerRequest;
      case 'testimony':
        return PostType.testimony;
      case 'announcement':
        return PostType.announcement;
      case 'file_share':
        return PostType.fileShare;
      case 'discussion':
      default:
        return PostType.discussion;
    }
  }

  String get displayName {
    switch (this) {
      case PostType.discussion:
        return 'Discussion';
      case PostType.prayerRequest:
        return 'Prayer Request';
      case PostType.testimony:
        return 'Praise Testimony';
      case PostType.announcement:
        return 'Announcement';
      case PostType.fileShare:
        return 'File Share';
    }
  }
}

class CommunityPost {
  final String id;
  final String programId;
  final String authorId;
  final PostType postType;
  final String title;
  final String content;
  final String? fileUrl;
  final bool isPinned;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;
  final String? authorName;

  CommunityPost({
    required this.id,
    required this.programId,
    required this.authorId,
    required this.postType,
    required this.title,
    required this.content,
    this.fileUrl,
    required this.isPinned,
    required this.likesCount,
    required this.commentsCount,
    required this.createdAt,
    this.authorName,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      id: json['id'] as String,
      programId: json['program_id'] as String,
      authorId: json['author_id'] as String,
      postType: PostTypeExtension.fromDbString(json['post_type'] as String? ?? 'discussion'),
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      fileUrl: json['file_url'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      authorName: json['profiles'] != null ? json['profiles']['full_name'] as String? : null,
    );
  }
}
