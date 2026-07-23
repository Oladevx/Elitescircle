import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App configuration — reads all env vars from .env file.
/// Access via AppConfig.instance throughout the app.
class AppConfig {
  AppConfig._();

  // ── Supabase ───────────────────────────────────────────────
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? _missing('SUPABASE_URL');
  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? _missing('SUPABASE_ANON_KEY');

  // ── NestJS API ─────────────────────────────────────────────
  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3001/api/v1';

  // ── Environment ────────────────────────────────────────────
  static String get environment =>
      dotenv.env['ENVIRONMENT'] ?? 'development';
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';

  // ── Platform Fee ───────────────────────────────────────────
  static double get platformFeePercent =>
      double.tryParse(dotenv.env['PLATFORM_FEE_PERCENT'] ?? '10') ?? 10.0;

  static String _missing(String key) {
    throw Exception('Missing required environment variable: $key');
  }
}
