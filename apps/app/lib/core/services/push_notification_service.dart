import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/features/notifications/repositories/notifications_repository.dart';

/// Top-level background handler — required by firebase_messaging to be a
/// static entry point outside any class.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final options = PushNotificationService.optionsFromEnvironment();
  if (options != null) {
    await Firebase.initializeApp(options: options);
  } else {
    await Firebase.initializeApp();
  }
  // Background deliveries are shown by the system tray; nothing else to do.
}

/// Real FCM push pipeline, Flutter side:
///  1. Initializes Firebase from --dart-define config (no bundled plist needed).
///  2. Registers / refreshes the FCM token into the `fcm_tokens` table
///     (consumed server-side by the NestJS notifications module).
///  3. Shows foreground pushes via flutter_local_notifications.
class PushNotificationService {
  PushNotificationService._();

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static FirebaseOptions? _optionsFromEnvironment() {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const messagingSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

    if (apiKey.isEmpty || appId.isEmpty || projectId.isEmpty) return null;

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: const String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    );
  }

  static FirebaseOptions? optionsFromEnvironment() => _optionsFromEnvironment();

  /// Safe to call before login; token registration waits for a signed-in user.
  static Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    final options = _optionsFromEnvironment();
    if (options == null) {
      debugPrint(
        'FIREBASE_* dart-defines not provided — push notifications disabled.',
      );
      return;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
    } catch (err) {
      debugPrint('Firebase init skipped: $err');
      return;
    }

    // Notification channel for foreground pushes (Android 13+ requires POST_NOTIFICATIONS,
    // declared in the AndroidManifest).
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      await _localNotifications.initialize(
        const InitializationSettings(android: androidSettings, iOS: iosSettings),
      );
    }

    final messaging = FirebaseMessaging.instance;

    // Respect the OS permission flow; don't force it at startup.
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    messaging.onTokenRefresh.listen((token) {
      _registerToken(token);
    });
    _registerToken(await messaging.getToken());
    // Only mark initialized after the full pipeline succeeded.
    _initialized = true;
  }

  static Future<void> _registerToken(String? token) async {
    if (token == null || token.isEmpty) return;
    // Require a logged-in user before writing to `fcm_tokens`.
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      final repo = NotificationsRepository();
      await repo.registerFcmToken(token);
    } catch (_) {
      // Not signed in yet — onTokenRefresh will fire again after login.
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (!defaultTargetPlatform.toString().contains('android') &&
        !defaultTargetPlatform.toString().contains('iOS')) {
      return;
    }
    const androidDetails = AndroidNotificationDetails(
      'elitescircle_push',
      'ElitesCircle Notifications',
      channelDescription: 'Mentorship updates, calls and announcements',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    await _localNotifications.show(
      message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch % 100000,
      message.notification?.title ?? 'ElitesCircle',
      message.notification?.body ?? '',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }
}
