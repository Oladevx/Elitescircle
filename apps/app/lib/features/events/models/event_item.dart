import 'package:elites_circle_app/core/utils/safe_parse.dart';
class EventTier {
  final String id;
  final String eventId;
  final String tierName;
  final int priceCents;
  final int totalCapacity;
  final int ticketsSold;

  EventTier({
    required this.id,
    required this.eventId,
    required this.tierName,
    required this.priceCents,
    required this.totalCapacity,
    required this.ticketsSold,
  });

  factory EventTier.fromJson(Map<String, dynamic> json) {
    return EventTier(
      id: json['id'] as String,
      eventId: (json['event_id'] ?? json['eventId'] ?? '') as String,
      tierName: (json['tier_name'] ?? json['tierName'] ?? 'General Pass') as String,
      priceCents: (json['price_cents'] ?? json['priceCents'] ?? 0) as int,
      totalCapacity: (json['total_capacity'] ?? json['totalCapacity'] ?? 100) as int,
      ticketsSold: (json['tickets_sold'] ?? json['ticketsSold'] ?? 0) as int,
    );
  }

  bool get isSoldOut => ticketsSold >= totalCapacity;
  int get remainingCapacity => totalCapacity - ticketsSold;
  String get formattedPrice => priceCents == 0 ? 'FREE' : '\$${(priceCents / 100).toStringAsFixed(2)}';
}

class EventItem {
  final String id;
  final String organizerId;
  final String title;
  final String description;
  final String location;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // 'upcoming', 'live', 'ended', 'cancelled'
  final List<EventTier> tiers;

  EventItem({
    required this.id,
    required this.organizerId,
    required this.title,
    required this.description,
    required this.location,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.tiers,
  });

  factory EventItem.fromJson(Map<String, dynamic> json) {
    return EventItem(
      id: json['id'] as String,
      organizerId: (json['organizer_id'] ?? json['organizerId'] ?? '') as String,
      title: json['title'] as String? ?? 'Christian Conference 2026',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? 'Dallas, TX',
      startTime: json['start_time'] != null ? safeParseDateTime(json['start_time']) : DateTime.now(),
      endTime: json['end_time'] != null ? safeParseDateTime(json['end_time']) : DateTime.now().add(const Duration(days: 2)),
      status: json['status'] as String? ?? 'upcoming',
      tiers: (json['tiers'] as List? ?? []).map((t) => EventTier.fromJson(t as Map<String, dynamic>)).toList(),
    );
  }

  bool get isCancelled => status == 'cancelled';
}
