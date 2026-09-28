import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';

/// Shared Dio factory — enforces sane timeouts on every API client.
///
/// Use this instead of bare `Dio()` so no request can hang forever.
Dio createDio({String? baseUrl, Dio? merge}) {
  final dio = merge ?? Dio();
  dio.options = BaseOptions(
    baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    contentType: 'application/json',
    responseType: ResponseType.json,
  );
  return dio;
}

/// Adds `Authorization: Bearer <token>` only when token is non-null/non-empty.
/// Prevents the `Bearer null` header bug.
Options authOptions(String? token, {Options? base}) {
  final headers = <String, dynamic>{...?base?.headers};
  if (token != null && token.isNotEmpty) {
    headers['Authorization'] = 'Bearer $token';
  }
  return (base ?? Options()).copyWith(headers: headers);
}
