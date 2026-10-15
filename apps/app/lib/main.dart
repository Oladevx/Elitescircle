import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/router/app_router.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/calls/widgets/incoming_call_listener.dart';
import 'package:elites_circle_app/core/services/push_notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Persists the Supabase session in the device's encrypted keystore
/// (Keychain on iOS, EncryptedSharedPreferences/Keystore on Android)
/// instead of plain-text SharedPreferences.
///
/// On web this is not used (flutter_secure_storage has no web backend);
/// the platform default applies there.
class SecureSessionStorage extends LocalStorage {
  static const _persistSessionKey = 'elites_circle_supabase_session';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  bool _isMobile = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async {
    if (!_isMobile) return false;
    return await _storage.read(key: _persistSessionKey) != null;
  }

  @override
  Future<String?> accessToken() async {
    if (!_isMobile) return null;
    return _storage.read(key: _persistSessionKey);
  }

  @override
  Future<void> removePersistedSession() async {
    if (!_isMobile) return;
    await _storage.delete(key: _persistSessionKey);
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    if (!_isMobile) return;
    await _storage.write(key: _persistSessionKey, value: persistSessionString);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final url = const String.fromEnvironment('SUPABASE_URL')
      .replaceAll('\uFEFF', '')
      .replaceAll('\u200B', '')
      .trim();
  final anonKey = const String.fromEnvironment('SUPABASE_ANON_KEY')
      .replaceAll('\uFEFF', '')
      .replaceAll('\u200B', '')
      .trim();

  if (url.isEmpty || anonKey.isEmpty) {
    debugPrint(
      'WARNING: Missing Supabase configuration. Supply SUPABASE_URL and '
      'SUPABASE_ANON_KEY via --dart-define.',
    );
  }

  try {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: kIsWeb ? null : SecureSessionStorage(),
      ),
    );
  } catch (e, st) {
    debugPrint('Supabase initialization error: $e\n$st');
  }

  // FCM push: on mobile only. Safe no-op on web.
  if (!kIsWeb) {
    try {
      await PushNotificationService.initialize();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('FCM initialization error: $e');
    }
  }

  runApp(
    const ProviderScope(
      child: ElitesCircleApp(),
    ),
  );
}

class ElitesCircleApp extends ConsumerWidget {
  const ElitesCircleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'ElitesCircle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) {
        return IncomingCallListener(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
