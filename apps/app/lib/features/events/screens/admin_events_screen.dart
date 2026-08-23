import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';

class AdminEventsScreen extends StatelessWidget {
  const AdminEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Events & Ticket Sales Oversight'),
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
                  'Platform Conferences & Event Ticketing',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                    'Monitor ticket sales volume, tier capacity enforcement, and bulk cancellation refunds.'),
                const SizedBox(height: AppSpacing.xl),
                ECEmptyState(
                  title: 'No Live Events Published',
                  message:
                      'Platform mentors have not published any ticketed conferences or summit events yet.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
