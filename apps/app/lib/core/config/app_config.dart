/// App configuration via compile-time `--dart-define` flags.
///
/// Nothing here is bundled from a runtime file, so no secret can accidentally
/// ship inside the app assets. All values are public, client-safe
/// (anon key only). Override with:
///   flutter run --dart-define=API_BASE_URL=https://.../api/v1
class AppConfig {
  AppConfig._();

  // Supabase
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://zniczbbjktgvxshymfsu.supabase.co',
  );
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  // NestJS API
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://elitescircle-api.onrender.com/api/v1',
  );

  /// Fail-fast guard for production: never ship localhost/cleartext HTTP.
  static void assertProdConfig() {
    if (isProduction) {
      final u = apiBaseUrl.toLowerCase();
      assert(!u.contains('localhost') && !u.contains('127.0.0.1'),
          'PROD apiBaseUrl must not point at localhost: $apiBaseUrl');
      assert(!u.startsWith('http://'),
          'PROD apiBaseUrl must use https: $apiBaseUrl');
      if (u.contains('localhost') || u.startsWith('http://')) {
        throw StateError('Invalid PROD apiBaseUrl: $apiBaseUrl');
      }
    }
  }

  // Environment
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';

  // Web / links (env-aware, no hardcoded prod URLs elsewhere).
  static const String siteUrl = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://elitescircle.web.app',
  );
  static const String verifyBaseUrl = String.fromEnvironment(
    'VERIFY_BASE_URL',
    defaultValue: 'https://elitescircle.web.app/verify-certificate',
  );
  static const String inviteLinkUrl = String.fromEnvironment(
    'INVITE_LINK_URL',
    defaultValue: 'https://elitescircle.web.app/#/landing',
  );
  static const String jitsiServerUrl = String.fromEnvironment(
    'JITSI_SERVER_URL',
    defaultValue: 'https://meet.jit.si',
  );

  // Platform fee
  static double get platformFeePercent =>
      double.tryParse(
        String.fromEnvironment('PLATFORM_FEE_PERCENT', defaultValue: '10'),
      ) ??
      10.0;
}
