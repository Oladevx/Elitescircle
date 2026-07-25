import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
                  'ElitesCircle Terms of Service',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text('Last Updated: July 25, 2026', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '1. Platform Overview',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ElitesCircle provides executive leadership coaching, faith-based mentorship, and digital learning. Mentors act as independent facilitators.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '2. Financial Terms & Platform Fee Split',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'All payments are processed securely via Stripe. A standard 10% platform net service fee is deducted from gross mentorship program sales to support operations, hosting, and AI services.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '3. Code of Conduct & Pastoral Guidance',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'AI prayer suggestions and study companions provide scriptural references and are not a substitute for qualified pastoral care or licensed professional therapy.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
