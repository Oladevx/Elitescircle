import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/router/app_router.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Public, client-safe defaults (anon key only — never a service-role key).
// Override at build time with:
//   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
const String kDefaultSupabaseUrl = 'https://zniczbbjktgvxshymfsu.supabase.co';
const String kDefaultSupabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpuaWN6YmJqa3RndnhzaHltZnN1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4OTU1MzYsImV4cCI6MjEwMDQ3MTUzNn0.vo4xAYZrAC1kxGzIt3k1F4M2YVShWW3971Aj78q0TyU';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const url = String.fromEnvironment('SUPABASE_URL', defaultValue: kDefaultSupabaseUrl);
  const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: kDefaultSupabaseAnonKey);

  await Supabase.initialize(
    url: url,
    anonKey: anonKey,
  );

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
    );
  }
}
