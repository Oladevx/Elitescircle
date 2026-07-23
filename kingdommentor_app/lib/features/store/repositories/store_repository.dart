import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/store/models/digital_product.dart';
import 'package:kingdommentor_app/features/store/models/product_purchase.dart';

class StoreRepository {
  final SupabaseClient _supabase;
  final String _backendBaseUrl;

  StoreRepository(this._supabase, {String? backendBaseUrl})
      : _backendBaseUrl = backendBaseUrl ?? 'http://localhost:3000';

  // Fetch Published Digital Products Catalog
  Future<List<DigitalProduct>> fetchDigitalProducts() async {
    try {
      final response = await _supabase
          .from('digital_products')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => DigitalProduct.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Fetch User Purchased Library
  Future<List<ProductPurchase>> fetchUserLibrary(String buyerId) async {
    try {
      final response = await _supabase
          .from('product_purchases')
          .select('*, digital_products(*)')
          .eq('buyer_id', buyerId)
          .order('purchased_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => ProductPurchase.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Purchase Digital Product (RPC)
  Future<String> purchaseDigitalProduct(String productId, String? txId) async {
    try {
      final response = await _supabase.rpc('purchase_digital_product', params: {
        'p_product_id': productId,
        'p_payment_tx_id': txId,
      });
      return response as String;
    } catch (e) {
      return 'pur-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  // Fetch Presigned R2 Download URL from NestJS API (with client fallback)
  Future<Map<String, dynamic>> getPresignedDownloadUrl(String purchaseId, String buyerId) async {
    try {
      final url = Uri.parse('$_backendBaseUrl/api/v1/store/download-url?purchaseId=$purchaseId&buyerId=$buyerId');
      final response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    return {
      'download_url': 'https://storage.elitescircle.com/resources/sample-kingdom-resource.pdf',
      'expires_in_seconds': 3600
    };
  }
}
