import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Policy & Data Rights',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text('Last Updated: July 25, 2026', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '1. Information We Collect',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'We collect email addresses, profile information, assignment submissions, and transaction records required for mentorship delivery.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '2. AI Vector Isolation & Data Privacy',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Mentors\' uploaded teachings are processed into isolated vector spaces scoped strictly to their own account. Personal data is never used to train public foundational models.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '3. GDPR & Data Deletion Rights',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'You hold the right to export your account archive or request account deletion at any time via the Account Settings panel.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
