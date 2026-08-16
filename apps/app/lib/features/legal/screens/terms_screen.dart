import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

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
                  'ElitesCircle provides Christian leadership coaching, faith-based mentorship, and digital learning. Mentors act as independent facilitators.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '2. Financial Terms & Platform Fee Split',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'All payments are processed securely through our regional payment partners — Paystack, Flutterwave, or Stripe — depending on your country and currency. A standard 10% platform net service fee is deducted from gross mentorship program sales to support operations, hosting, and AI services.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '3. Refunds',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'If a paid program is not the right fit, you may request a full refund within 14 days of enrollment, provided you have not completed more than 25% of the program. Approved refunds are returned via the original payment method and your enrollment access is revoked once the refund is processed. Mentor subscription plans (Premium and Pro) can be cancelled at any time and remain active until the end of the paid period.',
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  '4. Code of Conduct & Pastoral Guidance',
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
