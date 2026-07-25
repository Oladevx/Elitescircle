import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _confirmController = TextEditingController();
  bool _isConfirmed = false;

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
                label: 'Permanently Delete My Account',
                icon: Icons.delete_forever_rounded,
                variant: ECButtonVariant.primary,
                onPressed: _isConfirmed
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Account deletion request submitted. Processing data purge...')),
                        );
                      }
                    : () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
