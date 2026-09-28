import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/network/dio_client.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _confirmController = TextEditingController();
  bool _isConfirmed = false;
  bool _isDeleting = false;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _deleteAccount() async {
    setState(() => _isDeleting = true);
    try {
      // Client SDKs cannot delete auth users; this must go through the backend.
      final token = Supabase.instance.client.auth.currentSession?.accessToken;
      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please sign in again.');
      }
      try {
        await createDio().delete<void>(
          '${AppConfig.apiBaseUrl}/profiles/me',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
      } on DioException catch (e) {
        if (e.response?.statusCode == 404 || e.response?.statusCode == 501) {
          throw Exception('Not implemented - contact support');
        }
        final data = e.response?.data;
        if (data is Map && data['message'] is String) {
          throw Exception(data['message'] as String);
        }
        throw Exception('Account deletion failed. Try again.');
      }
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      // Do not show success snackbar on the deleted-account screen; the
      // router will send the signed-out user to landing.
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delete Account & Privacy Data'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account Deletion & Data Wiping',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Warning: Deleting your account will permanently purge your profile, program enrollments, progress notes, and certificate records from ElitesCircle in compliance with GDPR and App Store guidelines.',
              ),
              const SizedBox(height: AppSpacing.xl),

              TextField(
                controller: _confirmController,
                decoration: const InputDecoration(
                  labelText: 'Type "DELETE" to confirm',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  setState(() {
                    _isConfirmed = val.trim() == 'DELETE';
                  });
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              ECButton(
                label: _isDeleting ? 'Deleting...' : 'Permanently Delete My Account',
                icon: Icons.delete_forever_rounded,
                variant: ECButtonVariant.primary,
                onPressed: _isConfirmed && !_isDeleting ? _deleteAccount : () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
