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
    final response = await _supabase
        .from('digital_products')
        .select()
        .eq('is_published', true)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => DigitalProduct.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fetch User Purchased Library
  Future<List<ProductPurchase>> fetchUserLibrary(String buyerId) async {
    final response = await _supabase
        .from('product_purchases')
        .select('*, digital_products(*)')
        .eq('buyer_id', buyerId)
        .order('purchased_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => ProductPurchase.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Purchase Digital Product (RPC)
  Future<String> purchaseDigitalProduct(String productId, String? txId) async {
    final response = await _supabase.rpc('purchase_digital_product', params: {
      'p_product_id': productId,
      'p_payment_tx_id': txId,
    });
    return response as String;
  }

  // Fetch Presigned R2 Download URL from NestJS API
  Future<Map<String, dynamic>> getPresignedDownloadUrl(String purchaseId, String buyerId) async {
    final url = Uri.parse('$_backendBaseUrl/api/v1/store/download-url?purchaseId=$purchaseId&buyerId=$buyerId');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      final err = jsonDecode(response.body);
      throw Exception(err['message'] ?? 'Failed to issue download URL');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
