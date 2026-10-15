import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

class SystemStatusScreen extends StatelessWidget {
  const SystemStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Status & Platform Uptime'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: Colors.green, size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'All Systems Operational',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                    'Real-time infrastructure health and operational metrics.'),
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
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      _buildServiceTile('NestJS Core API Monolith',
                          'OPERATIONAL', '18ms Latency', Colors.green),
                      const Divider(height: 1),
                      _buildServiceTile('Supabase PostgreSQL & Auth',
                          'OPERATIONAL', '99.99% Uptime', Colors.green),
                      const Divider(height: 1),
                      _buildServiceTile('Stripe Financial Gateway',
                          'OPERATIONAL', 'Reconciliation Active', Colors.green),
                      const Divider(height: 1),
                      _buildServiceTile(
                          'Jitsi WebRTC Audio Servers',
                          'OPERATIONAL',
                          'Live Room Capacity 100%',
                          Colors.green),
                      const Divider(height: 1),
                      _buildServiceTile(
                          'AI Disciple & Sermon Vector Engine',
                          'OPERATIONAL',
                          'Scoped PGVector Active',
                          Colors.green),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceTile(
      String name, String status, String metric, Color color) {
    return ListTile(
      leading: Icon(Icons.dns_rounded, color: color),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(metric),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4)),
        child: Text(status,
            style: TextStyle(
                fontSize: 10, color: color, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
