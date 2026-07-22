class EventTicketTier {
  final String id;
  final String eventId;
  final String tierName;
  final double price;
  final int capacity;
  final int ticketsSold;

  EventTicketTier({
    required this.id,
    required this.eventId,
    required this.tierName,
    required this.price,
    required this.capacity,
    required this.ticketsSold,
  });

  bool get isSoldOut => ticketsSold >= capacity;

  factory EventTicketTier.fromJson(Map<String, dynamic> json) {
    return EventTicketTier(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      tierName: json['tier_name'] as String? ?? 'General',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      capacity: (json['capacity'] as num?)?.toInt() ?? 100,
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
    );
  }
}
