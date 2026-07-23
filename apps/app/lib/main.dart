import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Load Environment Variables ─────────────────────────────
  await dotenv.load(fileName: '.env');

  // ── Initialize Supabase ────────────────────────────────────
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  runApp(
    // ── Riverpod Root ─────────────────────────────────────────
    const ProviderScope(
      child: KingdomMentorApp(),
    ),
  );
}

class KingdomMentorApp extends ConsumerWidget {
  const KingdomMentorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'KingdomMentor',
      debugShowCheckedModeBanner: false,

      // ── Theme ───────────────────────────────────────────────
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      // ── Routing ─────────────────────────────────────────────
      routerConfig: router,
    );
  }
}
