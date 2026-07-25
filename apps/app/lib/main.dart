import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/router/app_router.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String kDefaultSupabaseUrl = 'https://zniczbbjktgvxshymfsu.supabase.co';
const String kDefaultSupabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpuaWN6YmJqa3RndnhzaHltZnN1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4OTU1MzYsImV4cCI6MjEwMDQ3MTUzNn0.vo4xAYZrAC1kxGzIt3k1F4M2YVShWW3971Aj78q0TyU';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load();
  } catch (_) {}

  final url = (dotenv.env['SUPABASE_URL'] != null && dotenv.env['SUPABASE_URL']!.isNotEmpty)
      ? dotenv.env['SUPABASE_URL']!
      : kDefaultSupabaseUrl;

  final anonKey = (dotenv.env['SUPABASE_ANON_KEY'] != null && dotenv.env['SUPABASE_ANON_KEY']!.isNotEmpty)
      ? dotenv.env['SUPABASE_ANON_KEY']!
      : kDefaultSupabaseAnonKey;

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
