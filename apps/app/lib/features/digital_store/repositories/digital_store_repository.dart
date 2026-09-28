import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/features/digital_store/models/digital_product.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/network/dio_client.dart';
class DigitalStoreRepository {
  DigitalStoreRepository({SupabaseClient? client, Dio? dio})
      : _client = client ?? Supabase.instance.client,
        _dio = dio ?? createDio();

  final SupabaseClient _client;
  final Dio _dio;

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
    if (user == null) return [];
    final buyerId = user.id;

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
    if (user == null) throw Exception('Please sign in to purchase.');
    final buyerId = user.id;
    final session = _client.auth.currentSession;
    if (session == null) throw Exception('Please sign in again to purchase.');

    // Prefer server-side checkout: fees/totals must be computed by the
    // backend so the client can never forge amounts or mark itself paid.
    try {
      await _dio.post<Map<String, dynamic>>(
        '${AppConfig.apiBaseUrl}/digital-store/checkout',
        options: Options(
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
        ),
        data: {'productId': productId},
      );
      return;
    } on DioException catch (e) {
      // Fall through to a pending order only when the checkout endpoint
      // is not deployed yet (404/501). Anything else is a real failure.
      final code = e.response?.statusCode;
      if (code != 404 && code != 501) {
        final data = e.response?.data;
        if (data is Map && data['message'] is String) {
          throw Exception(data['message'] as String);
        }
        throw Exception('Checkout could not be started. Try again.');
      }
    }

    final product = (await _client.from('digital_products').select('*').eq('id', productId).single());
    final priceCents = product['price_cents'] as int? ?? 0;
    final mentorId = product['mentor_id'] as String? ?? '';

    // Client-side fee math below is an ESTIMATE for display only.
    // Authoritative fees are computed server-side by the webhook.
    // final platformFeeCents = (priceCents * 0.10).round(); // server-side only

    await _client.from('digital_orders').insert({
      'product_id': productId,
      'buyer_id': buyerId,
      'mentor_id': mentorId,
      'amount_cents': priceCents,
      // payment must be confirmed by server webhook
      'status': 'pending',
    });
  }

  /// Requests a short-lived signed download URL from the NestJS API, which
  /// verifies the buyer's paid entitlement server-side before signing.
  Future<String> fetchSignedDownloadUrl(String productId) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw Exception('Please sign in to download your purchase.');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${AppConfig.apiBaseUrl}/downloads/digital-products/$productId',
        options: Options(
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
        ),
      );

      final data = response.data;
      final download = data?['downloadUrl'];
      if (download is Map && download['url'] is String) {
        return download['url'] as String;
      }
      if (data?['downloadUrl'] is String) {
        return data!['downloadUrl'] as String;
      }

      throw Exception('Download service returned an unexpected response.');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] is String) {
        throw Exception(data['message'] as String);
      }
      if (e.response?.statusCode == 403) {
        throw Exception('You must purchase this product before downloading it.');
      }
      throw Exception('Could not start the download. Check your connection and try again.');
    }
  }
}
