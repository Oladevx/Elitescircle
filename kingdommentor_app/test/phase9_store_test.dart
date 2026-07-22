import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/store/models/digital_product.dart';
import 'package:kingdommentor_app/features/store/models/product_purchase.dart';

void main() {
  group('Phase 9 Digital Store Unit Tests', () {
    test('DigitalProduct JSON Parsing', () {
      final json = {
        'id': '10101010-1010-1010-1010-101010101010',
        'mentor_id': '11111111-1111-1111-1111-111111111111',
        'title': 'Apostolic Intercession & Prophetic Handbook',
        'description': 'A comprehensive 200-page manual on watching in the Spirit.',
        'product_type': 'ebook_pdf',
        'price': 15.0,
        'r2_file_key': 'store/ebooks/intercession_manual.pdf',
        'file_size_bytes': 1548576,
        'is_published': true,
        'sales_count': 42,
      };

      final product = DigitalProduct.fromJson(json);
      expect(product.productType, ProductType.ebookPdf);
      expect(product.price, 15.0);
      expect(product.salesCount, 42);
    });

    test('ProductPurchase Download Count & Limit Rules', () {
      final json = {
        'id': '20202020-2020-2020-2020-202020202020',
        'product_id': '10101010-1010-1010-1010-101010101010',
        'buyer_id': '22222222-2222-2222-2222-222222222222',
        'amount_paid': 15.0,
        'status': 'completed',
        'download_count': 1,
        'max_downloads_allowed': 3,
        'purchased_at': '2026-01-01T00:00:00.000Z',
      };

      final purchase = ProductPurchase.fromJson(json);
      expect(purchase.downloadCount, 1);
      expect(purchase.maxDownloadsAllowed, 3);
      expect(purchase.downloadCount < purchase.maxDownloadsAllowed, true);
    });
  });
}
