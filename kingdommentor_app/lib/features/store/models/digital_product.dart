enum ProductType { ebookPdf, audioMp3, workbookPdf, gatedLink, resourceBundle }

extension ProductTypeExtension on ProductType {
  String get displayName {
    switch (this) {
      case ProductType.ebookPdf:
        return 'eBook (PDF)';
      case ProductType.audioMp3:
        return 'Audio Series (MP3)';
      case ProductType.workbookPdf:
        return 'Study Workbook';
      case ProductType.gatedLink:
        return 'Gated Masterclass Link';
      case ProductType.resourceBundle:
        return 'Resource Bundle';
    }
  }

  static ProductType fromDbString(String str) {
    switch (str.toLowerCase()) {
      case 'audio_mp3':
        return ProductType.audioMp3;
      case 'workbook_pdf':
        return ProductType.workbookPdf;
      case 'gated_link':
        return ProductType.gatedLink;
      case 'resource_bundle':
        return ProductType.resourceBundle;
      case 'ebook_pdf':
      default:
        return ProductType.ebookPdf;
    }
  }
}

class DigitalProduct {
  final String id;
  final String mentorId;
  final String title;
  final String description;
  final ProductType productType;
  final double price;
  final String? coverImageUrl;
  final String r2FileKey;
  final int fileSizeBytes;
  final bool isPublished;
  final int salesCount;

  DigitalProduct({
    required this.id,
    required this.mentorId,
    required this.title,
    required this.description,
    required this.productType,
    required this.price,
    this.coverImageUrl,
    required this.r2FileKey,
    required this.fileSizeBytes,
    required this.isPublished,
    required this.salesCount,
  });

  factory DigitalProduct.fromJson(Map<String, dynamic> json) {
    return DigitalProduct(
      id: json['id'] as String,
      mentorId: json['mentor_id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      productType: ProductTypeExtension.fromDbString(json['product_type'] as String? ?? 'ebook_pdf'),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      coverImageUrl: json['cover_image_url'] as String?,
      r2FileKey: json['r2_file_key'] as String? ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      isPublished: json['is_published'] as bool? ?? true,
      salesCount: (json['sales_count'] as num?)?.toInt() ?? 0,
    );
  }
}
