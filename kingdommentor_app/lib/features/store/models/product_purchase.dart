import 'package:kingdommentor_app/features/store/models/digital_product.dart';

class ProductPurchase {
  final String id;
  final String productId;
  final String buyerId;
  final double amountPaid;
  final String status;
  final int downloadCount;
  final int maxDownloadsAllowed;
  final DateTime purchasedAt;
  final DigitalProduct? product;

  ProductPurchase({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.amountPaid,
    required this.status,
    required this.downloadCount,
    required this.maxDownloadsAllowed,
    required this.purchasedAt,
    this.product,
  });

  factory ProductPurchase.fromJson(Map<String, dynamic> json) {
    return ProductPurchase(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      buyerId: json['buyer_id'] as String,
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'completed',
      downloadCount: (json['download_count'] as num?)?.toInt() ?? 0,
      maxDownloadsAllowed: (json['max_downloads_allowed'] as num?)?.toInt() ?? 3,
      purchasedAt: DateTime.parse(json['purchased_at'] as String? ?? DateTime.now().toIso8601String()),
      product: json['digital_products'] != null
          ? DigitalProduct.fromJson(json['digital_products'] as Map<String, dynamic>)
          : null,
    );
  }
}
