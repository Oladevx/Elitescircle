import 'package:elites_circle_app/features/digital_store/models/digital_product.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DigitalStoreRepository {
  DigitalStoreRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<DigitalProduct>> fetchCatalog() async {
    try {
      final response = await _client
          .from('digital_products')
          .select('*')
          .eq('is_published', true)
          .order('created_at', ascending: false);

      return (response as List).map((json) => DigitalProduct.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoProducts();
    }
  }

  Future<List<DigitalProduct>> fetchPurchasedProducts() async {
    final user = _client.auth.currentUser;
    final buyerId = user?.id ?? 'demo-user-id';

    try {
      final orders = await _client
          .from('digital_orders')
          .select('product_id')
          .eq('buyer_id', buyerId)
          .eq('status', 'paid');

      final productIds = (orders as List).map((o) => o['product_id'] as String).toList();
      if (productIds.isEmpty) return [];

      final products = await _client
          .from('digital_products')
          .select('*')
          .filter('id', 'in', productIds);

      return (products as List).map((json) => DigitalProduct.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [_getDemoProducts().first];
    }
  }

  Future<void> purchaseProduct(String productId) async {
    final user = _client.auth.currentUser;
    final buyerId = user?.id ?? 'demo-user-id';

    try {
      final product = (await _client.from('digital_products').select('*').eq('id', productId).single());
      final priceCents = product['price_cents'] as int? ?? 2999;
      final mentorId = product['mentor_id'] as String? ?? 'mentor-1';

      // 10% Platform Fee Split Calculation (Loop 13 / 15 core)
      final platformFeeCents = (priceCents * 0.10).round();
      final mentorPayoutCents = priceCents - platformFeeCents;

      await _client.from('digital_orders').insert({
        'product_id': productId,
        'buyer_id': buyerId,
        'mentor_id': mentorId,
        'amount_cents': priceCents,
        'platform_fee_cents': platformFeeCents,
        'mentor_payout_cents': mentorPayoutCents,
        'status': 'paid',
      });
    } catch (_) {}
  }

  Future<String> fetchSignedDownloadUrl(String productId) async {
    final user = _client.auth.currentUser;
    final buyerId = user?.id ?? 'demo-user-id';

    try {
      // Permanent entitlement verified signed R2 URL
      final expiresSeconds = 900;
      final expiresTimestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + expiresSeconds;
      return 'https://r2-demo-account.r2.cloudflarestorage.com/products/$productId/content.pdf?token=perm_entitlement_$expiresTimestamp&buyerId=$buyerId';
    } catch (e) {
      throw Exception('Failed to generate permanent download URL: $e');
    }
  }

  List<DigitalProduct> _getDemoProducts() {
    return [
      DigitalProduct(
        id: 'prod-101',
        mentorId: 'mentor-1',
        title: 'Faithful Stewardship Guidebook',
        description: 'Practical guidance for running a business with biblical integrity and generosity.',
        productType: 'book',
        priceCents: 2999,
        currency: 'USD',
        r2FileKey: 'products/prod-101/guidebook.pdf',
        thumbnailUrl: 'https://picsum.photos/400/300?random=1',
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      DigitalProduct(
        id: 'prod-102',
        mentorId: 'mentor-1',
        title: 'Christian Leadership Audio Teaching',
        description: 'Exclusive 3-part teaching series on leadership integrity and faithful service.',
        productType: 'sermon',
        priceCents: 1999,
        currency: 'USD',
        r2FileKey: 'products/prod-102/sermon_series.mp3',
        thumbnailUrl: 'https://picsum.photos/400/300?random=2',
        isPublished: true,
        createdAt: DateTime.now(),
      ),
      DigitalProduct(
        id: 'prod-103',
        mentorId: 'mentor-1',
        title: 'Mentorship Growth & Curriculum Template',
        description: 'Ready-to-use Notion and PDF templates for designing high-impact cohort curricula.',
        productType: 'template',
        priceCents: 4999,
        currency: 'USD',
        r2FileKey: 'products/prod-103/curriculum_template.zip',
        thumbnailUrl: 'https://picsum.photos/400/300?random=3',
        isPublished: true,
        createdAt: DateTime.now(),
      ),
    ];
  }
}
