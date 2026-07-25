import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';

class MentorDashboardHomeScreen extends StatelessWidget {
  const MentorDashboardHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentor Overview Dashboard'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Back, Dr. Sarah Vance',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Here is your mentorship impact and upcoming session schedule for today.'),
                      ],
                    ),
                    ECButton(
                      label: 'Create New Program',
                      icon: Icons.add,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Metrics Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isDesktop ? 4 : 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: isDesktop ? 1.8 : 1.4,
                  children: [
                    _buildMetricCard(context, 'Net Revenue', '\$14,850', Icons.payments_rounded, Colors.green),
                    _buildMetricCard(context, 'Active Students', '48 Students', Icons.groups_rounded, Colors.blue),
                    _buildMetricCard(context, 'Average Rating', '4.95 ⭐ (48)', Icons.star_rounded, Colors.amber),
                    _buildMetricCard(context, 'Completion Rate', '94.2%', Icons.task_alt_rounded, Colors.purple),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                Text(
                  'Upcoming Live Mentorship Sessions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),

                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      ListTile(
                        leading: const CircleAvatar(backgroundColor: Colors.purple, child: Icon(Icons.video_camera_front, color: Colors.white)),
                        title: const Text('Kingdom Executive Leadership Cohort Q&A', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Today at 4:00 PM • 14 Enrolled Students'),
                        trailing: ECButton(
                          label: 'Start Live Jitsi Session',
                          size: ECButtonSize.small,
                          onPressed: () {},
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.person, color: Colors.white)),
                        title: const Text('1-on-1 Strategy Session with David K.', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Tomorrow at 10:00 AM • 1-on-1 Booking'),
                        trailing: OutlinedButton(
                          onPressed: () {},
                          child: const Text('View Booking'),
                        ),
                      ),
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

  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
