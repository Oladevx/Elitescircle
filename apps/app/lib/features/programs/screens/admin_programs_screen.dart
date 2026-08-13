import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

class AdminProgramsScreen extends StatelessWidget {
  const AdminProgramsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Programs Oversight & Moderation'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Platform Mentorship Programs Oversight',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                    'Audit published programs, verify pricing tiers, and monitor compliance.'),
                const SizedBox(height: AppSpacing.xl),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  child: const ListTile(
                    leading: Icon(Icons.info_outline, color: Colors.grey),
                    title: Text('No programs to review yet'),
                    subtitle: Text(
                        'Published mentor programs will appear here for oversight.'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
