enum EventFormat { virtual, inPerson, hybrid }

extension EventFormatExtension on EventFormat {
  String get displayName {
    switch (this) {
      case EventFormat.virtual:
        return 'Virtual Stream';
      case EventFormat.inPerson:
        return 'In-Person Gathering';
      case EventFormat.hybrid:
        return 'Hybrid (Virtual + Physical)';
    }
  }

  static EventFormat fromDbString(String str) {
    switch (str.toLowerCase()) {
      case 'in_person':
        return EventFormat.inPerson;
      case 'hybrid':
        return EventFormat.hybrid;
      case 'virtual':
      default:
        return EventFormat.virtual;
    }
  }
}

class KingdomEvent {
  final String id;
  final String hostMentorId;
  final String title;
  final String description;
  final EventFormat eventFormat;
  final String? bannerImageUrl;
  final String? venueName;
  final String? venueAddress;
  final String? virtualStreamUrl;
  final DateTime startTime;
  final DateTime endTime;
  final bool isPublished;

  KingdomEvent({
    required this.id,
    required this.hostMentorId,
    required this.title,
    required this.description,
    required this.eventFormat,
    this.bannerImageUrl,
    this.venueName,
    this.venueAddress,
    this.virtualStreamUrl,
    required this.startTime,
    required this.endTime,
    required this.isPublished,
  });

  factory KingdomEvent.fromJson(Map<String, dynamic> json) {
    return KingdomEvent(
      id: json['id'] as String,
      hostMentorId: json['host_mentor_id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      eventFormat: EventFormatExtension.fromDbString(json['event_format'] as String? ?? 'virtual'),
      bannerImageUrl: json['banner_image_url'] as String?,
      venueName: json['venue_name'] as String?,
      venueAddress: json['venue_address'] as String?,
      virtualStreamUrl: json['virtual_stream_url'] as String?,
      startTime: DateTime.parse(json['start_time'] as String? ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['end_time'] as String? ?? DateTime.now().toIso8601String()),
      isPublished: json['is_published'] as bool? ?? true,
    );
  }
}
