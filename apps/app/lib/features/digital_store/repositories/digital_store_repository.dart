import 'package:elites_circle_app/features/digital_store/models/digital_product.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DigitalStoreRepository {
  DigitalStoreRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<DigitalProduct>> fetchCatalog() async {
    final response = await _client
        .from('digital_products')
        .select('*')
        .eq('is_published', true)
        .order('created_at', ascending: false);

    return (response as List).map((json) => DigitalProduct.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<DigitalProduct>> fetchPurchasedProducts() async {
    final user = _client.auth.currentUser;
    final buyerId = user!.id;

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
  }

  Future<void> purchaseProduct(String productId) async {
    final user = _client.auth.currentUser;
    final buyerId = user!.id;

    final product = (await _client.from('digital_products').select('*').eq('id', productId).single());
    final priceCents = product['price_cents'] as int? ?? 0;
    final mentorId = product['mentor_id'] as String? ?? '';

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
  }

  Future<String> fetchSignedDownloadUrl(String productId) async {
    throw UnimplementedError('Signed storage URLs require the backend R2 service to be wired.');
  }
}
