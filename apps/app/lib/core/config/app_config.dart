/// App configuration via compile-time `--dart-define` flags.
///
/// Nothing here is bundled from a runtime file, so no secret can accidentally
/// ship inside the app assets. All values are public, client-safe
/// (anon key only). Override with:
///   flutter run --dart-define=API_BASE_URL=https://.../api/v1
class AppConfig {
  AppConfig._();

  // ── Supabase ───────────────────────────────────────────────
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  // ── NestJS API ─────────────────────────────────────────────
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3001/api/v1',
  );

  // ── Environment ────────────────────────────────────────────
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';

  // ── Platform Fee ───────────────────────────────────────────
  static double get platformFeePercent =>
      double.tryParse(
        String.fromEnvironment('PLATFORM_FEE_PERCENT', defaultValue: '10'),
      ) ??
      10.0;
}
