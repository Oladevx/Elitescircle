import 'package:elites_circle_app/core/utils/safe_parse.dart';
class DigitalProduct {
  final String id;
  final String mentorId;
  final String title;
  final String description;
  final String productType; // 'book', 'sermon', 'template', 'course_bundle'
  final int priceCents;
  final String currency;
  final String r2FileKey;
  final String? thumbnailUrl;
  final bool isPublished;
  final DateTime createdAt;

  DigitalProduct({
    required this.id,
    required this.mentorId,
    required this.title,
    required this.description,
    required this.productType,
    required this.priceCents,
    this.currency = 'USD',
    required this.r2FileKey,
    this.thumbnailUrl,
    this.isPublished = true,
    required this.createdAt,
  });

  factory DigitalProduct.fromJson(Map<String, dynamic> json) {
    return DigitalProduct(
      id: json['id'] as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      title: json['title'] as String? ?? 'Standalone Digital Resource',
      description: json['description'] as String? ?? '',
      productType: (json['product_type'] ?? json['productType'] ?? 'book') as String,
      priceCents: (json['price_cents'] ?? json['priceCents'] ?? 0) as int,
      currency: json['currency'] as String? ?? 'USD',
      r2FileKey: (json['r2_file_key'] ?? json['r2FileKey'] ?? '') as String,
      thumbnailUrl: (json['thumbnail_url'] ?? json['thumbnailUrl']) as String?,
      isPublished: (json['is_published'] ?? json['isPublished'] ?? true) as bool,
      createdAt: json['created_at'] != null ? safeParseDateTime(json['created_at']) : DateTime.now(),
    );
  }

  String get formattedPrice => '\$${(priceCents / 100).toStringAsFixed(2)}';
  String get typeLabel => productType.replaceAll('_', ' ').toUpperCase();
}
