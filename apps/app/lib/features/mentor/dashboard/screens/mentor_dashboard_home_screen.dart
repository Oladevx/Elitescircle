import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/live_sessions/widgets/create_live_class_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_glass_card.dart';

/// World-Class 2026 SaaS Mentor Dashboard (Raycast / Stripe / Linear Aesthetic)
class MentorDashboardHomeScreen extends StatefulWidget {
  const MentorDashboardHomeScreen({super.key});

  @override
  State<MentorDashboardHomeScreen> createState() => _MentorDashboardHomeScreenState();
}

class _MentorDashboardHomeScreenState extends State<MentorDashboardHomeScreen> {
  bool _showEmptyState = false;

  final List<Map<String, dynamic>> _activities = [
    {
      'id': 'act_1',
      'studentName': 'Sarah Jenkins',
      'avatarUrl': 'https://i.pravatar.cc/150?img=32',
      'action': 'submitted Module 2 Assignment: Covenant Leadership',
      'timestamp': '12m ago',
      'type': 'submission',
    },
    {
      'id': 'act_2',
      'studentName': 'David K. O\'Connor',
      'avatarUrl': 'https://i.pravatar.cc/150?img=12',
      'action': 'booked a 1-on-1 Executive Strategy Session',
      'timestamp': '45m ago',
      'type': 'booking',
    },
    {
      'id': 'act_3',
      'studentName': 'Rachel Vance',
      'avatarUrl': 'https://i.pravatar.cc/150?img=47',
      'action': 'asked a question in Kingdom Economics Cohort',
      'timestamp': '2h ago',
      'type': 'question',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Mentor Executive Console'),
            const SizedBox(width: AppSpacing.sm),
            const ECBadge(
              label: 'VERIFIED MENTOR',
              variant: ECBadgeVariant.warning,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showEmptyState ? Icons.dashboard_rounded : Icons.filter_none_rounded,
              size: 20,
            ),
            tooltip: _showEmptyState ? 'View Active Dashboard' : 'Simulate Empty State',
            onPressed: () {
              setState(() {
                _showEmptyState = !_showEmptyState;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.go('/mentor/notifications'),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(RouteNames.mentorPrograms),
        backgroundColor: theme.colorScheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Program', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1240),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _showEmptyState
              ? _buildEmptyState(context, theme)
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── 1. Hero & Welcome Section ───────────────────────
                      _buildHeroSection(context, theme, isDesktop, isDark),
                      const SizedBox(height: AppSpacing.xl),

                      // ── 2. KPI Metrics Grid (Raycast/Stripe Style) ─────
                      _buildMetricsGrid(context, theme, isDesktop, isTablet),
                      const SizedBox(height: AppSpacing.xl),

                      // ── 3. Primary Operations Layout Split ──────────────
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  _buildUpcomingSessionsCard(context, theme, isDark),
                                  const SizedBox(height: AppSpacing.xl),
                                  _buildActivityFeedCard(context, theme, isDark),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(
                              flex: 1,
                              child: Column(
                                children: [
                                  _buildQuickActionsCard(context, theme, isDark),
                                  const SizedBox(height: AppSpacing.xl),
                                  _buildPayoutsSummaryCard(context, theme, isDark),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _buildUpcomingSessionsCard(context, theme, isDark),
                        const SizedBox(height: AppSpacing.xl),
                        _buildActivityFeedCard(context, theme, isDark),
                        const SizedBox(height: AppSpacing.xl),
                        _buildQuickActionsCard(context, theme, isDark),
                        const SizedBox(height: AppSpacing.xl),
                        _buildPayoutsSummaryCard(context, theme, isDark),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, ThemeData theme, bool isDesktop, bool isDark) {
    const emeraldColor = Color(0xFF10B981);
    return ECGlassCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: emeraldColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: emeraldColor,
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'LIVE ONLINE • COHORT ACTIVE',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: emeraldColor,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (isDesktop)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good afternoon, Dr. Emmanuel Vance',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'You have 1 live session scheduled today and 3 pending student assignment reviews.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Row(
                  children: [
                    ECButton(
                      label: 'Create Live Class',
                      icon: Icons.video_call_rounded,
                      onPressed: () => CreateLiveClassModal.show(context),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ECButton(
                      label: 'Create Cohort',
                      icon: Icons.add_rounded,
                      variant: ECButtonVariant.secondary,
                      onPressed: () => context.go(RouteNames.mentorCohorts),
                    ),
                  ],
                ),
              ],
            )
          else ...[
            Text(
              'Good afternoon, Dr. Emmanuel Vance',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'You have 1 live session scheduled today and 3 pending reviews.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ECButton(
                  label: 'Start Live Jitsi',
                  icon: Icons.video_call_rounded,
                  onPressed: () => context.go(RouteNames.mentorLiveSessions),
                ),
                ECButton(
                  label: 'Create Cohort',
                  icon: Icons.add_rounded,
                  variant: ECButtonVariant.secondary,
                  onPressed: () => context.go(RouteNames.mentorCohorts),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, ThemeData theme, bool isDesktop, bool isTablet) {
    const emeraldColor = Color(0xFF10B981);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 4 : (isTablet ? 2 : 1),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: isDesktop ? 1.7 : (isTablet ? 1.7 : 2.2),
      children: [
        _buildMetricTile(
          context,
          theme,
          title: 'Gross Revenue',
          value: '\$14,850.00',
          trend: '+18.4% vs last mo',
          trendPositive: true,
          icon: Icons.payments_rounded,
          accentColor: Colors.amber,
        ),
        _buildMetricTile(
          context,
          theme,
          title: 'Active Students',
          value: '48 Students',
          trend: '+6 new this week',
          trendPositive: true,
          icon: Icons.groups_rounded,
          accentColor: Colors.blue,
        ),
        _buildMetricTile(
          context,
          theme,
          title: 'Average Rating',
          value: '4.95 ⭐',
          trend: '48 Verified Reviews',
          trendPositive: true,
          icon: Icons.star_rounded,
          accentColor: Colors.purple,
        ),
        _buildMetricTile(
          context,
          theme,
          title: 'Completion Rate',
          value: '94.2%',
          trend: '+3.1% completion',
          trendPositive: true,
          icon: Icons.task_alt_rounded,
          accentColor: emeraldColor,
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context,
    ThemeData theme, {
    required String title,
    required String value,
    required String trend,
    required bool trendPositive,
    required IconData icon,
    required Color accentColor,
  }) {
    const emeraldColor = Color(0xFF10B981);
    return ECGlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
            ],
          ),
          Text(
            value,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Row(
            children: [
              Icon(
                trendPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                size: 14,
                color: trendPositive ? emeraldColor : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                trend,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: trendPositive ? emeraldColor : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingSessionsCard(BuildContext context, ThemeData theme, bool isDark) {
    return ECGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.video_camera_front_rounded, color: Colors.purple),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Upcoming Live Sessions',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => context.go(RouteNames.mentorLiveSessions),
                child: const Text('View All Schedule'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Colors.purple,
              child: Icon(Icons.videocam_rounded, color: Colors.white, size: 20),
            ),
            title: const Text('Kingdom Executive Leadership Cohort Q&A', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Today at 4:00 PM EST • 14 Enrolled Students'),
            trailing: ECButton(
              label: 'Join Room',
              size: ECButtonSize.small,
              onPressed: () => context.go(RouteNames.mentorLiveSessions),
            ),
          ),
          const Divider(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.person_rounded, color: Colors.white, size: 20),
            ),
            title: const Text('1-on-1 Executive Coaching with David K.', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Tomorrow at 10:00 AM EST • 1-on-1 Session'),
            trailing: OutlinedButton(
              onPressed: () => context.go(RouteNames.mentorBooking),
              child: const Text('Details'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityFeedCard(BuildContext context, ThemeData theme, bool isDark) {
    return ECGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Student Activity Feed',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const ECBadge(label: 'REALTIME', variant: ECBadgeVariant.primary),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _activities.length,
            separatorBuilder: (_, __) => const Divider(height: 16),
            itemBuilder: (context, index) {
              final act = _activities[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(act['avatarUrl']),
                ),
                title: RichText(
                  text: TextSpan(
                    style: theme.textTheme.bodyMedium,
                    children: [
                      TextSpan(text: act['studentName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ' ${act['action']}'),
                    ],
                  ),
                ),
                subtitle: Text(act['timestamp'], style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard(BuildContext context, ThemeData theme, bool isDark) {
    return ECGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.library_add_rounded, color: Colors.purple),
            title: const Text('Add Curriculum Module'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go('/mentor/curriculum'),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.groups_rounded, color: Colors.blue),
            title: const Text('Manage Cohort Students'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go(RouteNames.mentorStudents),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.account_balance_wallet_rounded, color: Colors.amber),
            title: const Text('Withdraw Payout Balance'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go(RouteNames.mentorPayouts),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutsSummaryCard(BuildContext context, ThemeData theme, bool isDark) {
    const emeraldColor = Color(0xFF10B981);
    return ECGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Payout Balance',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '\$4,320.00',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: emeraldColor,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '10% Platform net fee already deducted. Automated Stripe payout scheduled for Friday.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          ECButton(
            label: 'Instant Payout',
            fullWidth: true,
            onPressed: () => context.go(RouteNames.mentorPayouts),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Center(
      child: ECGlassCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.rocket_launch_rounded, size: 64, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Welcome to Your Mentor Console!',
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You have zero active cohorts or published programs. Create your first mentorship program to launch your journey on ElitesCircle.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ECButton(
              label: 'Launch First Mentorship Program',
              icon: Icons.add_rounded,
              onPressed: () => context.go(RouteNames.mentorPrograms),
            ),
          ],
        ),
      ),
    );
  }
}
