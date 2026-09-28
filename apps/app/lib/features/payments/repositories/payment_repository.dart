import 'dart:math';

import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/network/dio_client.dart';
class PaymentIntentResult {
  const PaymentIntentResult({
    required this.paymentId,
    required this.provider,
    required this.amountCents,
    required this.currency,
    required this.status,
    this.checkoutUrl,
    this.providerTxId,
    this.isIdempotentReplay = false,
  });

  factory PaymentIntentResult.fromJson(Map<String, dynamic> json) {
    return PaymentIntentResult(
      paymentId: json['paymentId'] as String,
      provider: json['provider'] as String? ?? '',
      amountCents: (json['amountCents'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      status: json['status'] as String? ?? 'pending',
      checkoutUrl: json['checkoutUrl'] as String?,
      providerTxId: json['providerTxId'] as String?,
      isIdempotentReplay: json['isIdempotent'] as bool? ?? false,
    );
  }

  final String paymentId;
  final String provider;
  final int amountCents;
  final String currency;
  final String status;
  final String? checkoutUrl;
  final String? providerTxId;
  final bool isIdempotentReplay;
}

/// Calls the NestJS payments API. The server creates the payment record,
/// initializes the provider intent (Paystack/Flutterwave/Stripe), and returns
/// a hosted checkout URL; enrollment is activated server-side by the verified
/// webhook after payment succeeds — never by the client.
class PaymentRepository {
  PaymentRepository({Dio? dio, SupabaseClient? client})
      : _dio = dio ?? createDio(),
        _client = client ?? Supabase.instance.client;

  final Dio _dio;
  final SupabaseClient _client;

  Future<PaymentIntentResult> createProgramIntent({
    required String programId,
    String? enrollmentId,
    String? providerOverride,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw Exception('Please sign in again to start checkout.');
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '${AppConfig.apiBaseUrl}/payments/intent',
        options: Options(
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
        ),
        data: {
          'programId': programId,
          'idempotencyKey': _generateIdempotencyKey(),
          if (enrollmentId != null) 'enrollmentId': enrollmentId,
          if (providerOverride != null) 'providerOverride': providerOverride,
        },
      );

      return PaymentIntentResult.fromJson(response.data!);
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  String _generateIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  String _errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (e.response?.statusCode == 401) {
      return 'Your session has expired. Please sign in again.';
    }
    return 'Checkout could not be started. Check your connection and try again.';
  }
}
