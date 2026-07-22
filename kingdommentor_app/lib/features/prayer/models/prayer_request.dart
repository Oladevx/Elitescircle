enum PrayerCategory { healing, deliverance, family, financial, callingDestiny, salvation, general }
enum PrayerVisibility { publicRoom, mentorOnly, anonymousPublic }
enum RequestKind { prayerRequest, praiseReport }

extension PrayerCategoryExtension on PrayerCategory {
  String toDbString() {
    switch (this) {
      case PrayerCategory.healing:
        return 'healing';
      case PrayerCategory.deliverance:
        return 'deliverance';
      case PrayerCategory.family:
        return 'family';
      case PrayerCategory.financial:
        return 'financial';
      case PrayerCategory.callingDestiny:
        return 'calling_destiny';
      case PrayerCategory.salvation:
        return 'salvation';
      case PrayerCategory.general:
      default:
        return 'general';
    }
  }

  static PrayerCategory fromDbString(String str) {
    switch (str.toLowerCase()) {
      case 'healing':
        return PrayerCategory.healing;
      case 'deliverance':
        return PrayerCategory.deliverance;
      case 'family':
        return PrayerCategory.family;
      case 'financial':
        return PrayerCategory.financial;
      case 'calling_destiny':
        return PrayerCategory.callingDestiny;
      case 'salvation':
        return PrayerCategory.salvation;
      case 'general':
      default:
        return PrayerCategory.general;
    }
  }

  String get displayName {
    switch (this) {
      case PrayerCategory.healing:
        return 'Divine Healing';
      case PrayerCategory.deliverance:
        return 'Freedom & Deliverance';
      case PrayerCategory.family:
        return 'Family & Marriage';
      case PrayerCategory.financial:
        return 'Financial Breakthrough';
      case PrayerCategory.callingDestiny:
        return 'Calling & Destiny';
      case PrayerCategory.salvation:
        return 'Salvation & Restorations';
      case PrayerCategory.general:
        return 'General Prayer';
    }
  }
}

class PrayerRequest {
  final String id;
  final String? authorId;
  final bool isAnonymous;
  final String? targetMentorId;
  final RequestKind requestKind;
  final PrayerCategory category;
  final PrayerVisibility visibility;
  final String title;
  final String content;
  final int intercessorCount;
  final bool isAnswered;
  final DateTime createdAt;

  PrayerRequest({
    required this.id,
    this.authorId,
    required this.isAnonymous,
    this.targetMentorId,
    required this.requestKind,
    required this.category,
    required this.visibility,
    required this.title,
    required this.content,
    required this.intercessorCount,
    required this.isAnswered,
    required this.createdAt,
  });

  factory PrayerRequest.fromJson(Map<String, dynamic> json) {
    return PrayerRequest(
      id: json['id'] as String,
      authorId: json['author_id'] as String?,
      isAnonymous: json['is_anonymous'] as bool? ?? false,
      targetMentorId: json['target_mentor_id'] as String?,
      requestKind: json['request_kind'] == 'praise_report' ? RequestKind.praiseReport : RequestKind.prayerRequest,
      category: PrayerCategoryExtension.fromDbString(json['category'] as String? ?? 'general'),
      visibility: PrayerVisibility.values.firstWhere(
        (e) => e.name == (json['visibility'] as String? ?? 'publicRoom'),
        orElse: () => PrayerVisibility.publicRoom,
      ),
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      intercessorCount: (json['intercessor_count'] as num?)?.toInt() ?? 0,
      isAnswered: json['is_answered'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
