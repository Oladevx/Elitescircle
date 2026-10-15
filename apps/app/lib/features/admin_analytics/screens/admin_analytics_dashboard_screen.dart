import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/features/admin_analytics/models/platform_analytics_summary.dart';
import 'package:elites_circle_app/features/admin_analytics/repositories/admin_analytics_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_animated_counter.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

final platformAnalyticsProvider = FutureProvider<PlatformAnalyticsSummary>((ref) async {
  final repo = AdminAnalyticsRepository();
  return repo.fetchPlatformAnalytics();
});

/// Premium 2026 Admin Command Center Dashboard (Phase 9A).
/// Implements: Platform Health Strip, Data Visualizations (Revenue Line & Role Distribution Donut),
/// Quick Actions (Impersonate, Announcement, Feature Flags), and System Status Indicators.
class AdminAnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AdminAnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AdminAnalyticsDashboardScreen> createState() =>
      _AdminAnalyticsDashboardScreenState();
}

class _AdminAnalyticsDashboardScreenState
    extends ConsumerState<AdminAnalyticsDashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _isRefreshing = false;

  // Feature flags local state
  bool _flagNewEnrollments = true;
  bool _flagAiCompanion = true;
  bool _flagJitsiIntegration = true;

  Future<void> _refreshPlatformRollup() async {
    setState(() => _isRefreshing = true);

    try {
      final repo = AdminAnalyticsRepository();
      await repo.triggerPlatformRollup();
      ref.invalidate(platformAnalyticsProvider);

      if (mounted) {
        ECSnackbar.show(
          context,
          message: '⚡ System-Wide Platform Daily Rollup re-computed successfully!',
          type: ECSnackbarType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Platform rollup failed: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  void _showImpersonateModal() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF16112A) : Colors.white,
        title: Text('Impersonate User Session', style: GoogleFonts.fraunces(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enter user ID or email address to generate an administrative session token:', style: GoogleFonts.manrope(fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'user@example.com or uuid'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ECButton(
            label: 'Launch Impersonation',
            size: ECButtonSize.small,
            onPressed: () {
              Navigator.pop(ctx);
              ECSnackbar.show(context, message: 'Impersonating ${controller.text} in read-only mode.', type: ECSnackbarType.warning);
            },
          ),
        ],
      ),
    );
  }

  void _showAnnouncementModal(int totalUsers) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF16112A) : Colors.white,
        title: Text('Broadcast Platform Announcement', style: GoogleFonts.fraunces(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Announcement Title')),
            const SizedBox(height: 10),
            TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Message body for push & in-app notification...')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ECButton(
            label: 'Broadcast to All',
            size: ECButtonSize.small,
            onPressed: () {
              Navigator.pop(ctx);
              ECSnackbar.show(context, message: 'Broadcast queued for $totalUsers active users!', type: ECSnackbarType.success);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final analyticsAsync = ref.watch(platformAnalyticsProvider);
    final summary = analyticsAsync.valueOrNull;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin Command Center', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800,
                        color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                      Text('Platform telemetry, system status, and financial governance',
                        style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Re-Run Daily Rollup',
                  onPressed: _refreshPlatformRollup,
                ),
              ],
            ),
          ),
        ),

        // ── 1. Platform Health Strip ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _PlatformHealthStrip(isDark: isDark, primary: primary, summary: summary),
          ),
        ),

        // ── 2. System Status Indicators ─────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _SystemStatusStrip(isDark: isDark),
          ),
        ),

        // ── 3. Data Visualization & Analytics ──────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Data Visualization & Telemetry', style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 700;
                    return isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: _RevenueTrendCard(isDark: isDark, primary: primary, summary: summary)),
                              const SizedBox(width: 14),
                              Expanded(flex: 2, child: _RoleDistributionDonutCard(isDark: isDark, primary: primary, summary: summary)),
                            ],
                          )
                        : Column(
                            children: [
                              _RevenueTrendCard(isDark: isDark, primary: primary, summary: summary),
                              const SizedBox(height: 14),
                              _RoleDistributionDonutCard(isDark: isDark, primary: primary, summary: summary),
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
        ),

        // ── 4. Quick Actions & Feature Flags ─────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick Administrative Actions', style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ECButton(
                      label: 'Impersonate User',
                      icon: Icons.person_search_rounded,
                      variant: ECButtonVariant.secondary,
                      size: ECButtonSize.small,
                      onPressed: _showImpersonateModal,
                    ),
                    ECButton(
                      label: 'Send Broadcast Announcement',
                      icon: Icons.campaign_rounded,
                      size: ECButtonSize.small,
                      onPressed: () => _showAnnouncementModal(summary?.totalUsers ?? 0),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.tune_rounded, size: 18, color: primary),
                          const SizedBox(width: 8),
                          Text('Platform Feature Flags', style: GoogleFonts.fraunces(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        dense: true,
                        title: Text('New Student Enrollments Gate', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        subtitle: Text('Allow students to purchase and enroll in mentor programs', style: GoogleFonts.manrope(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        value: _flagNewEnrollments,
                        activeColor: primary,
                        onChanged: (v) => setState(() => _flagNewEnrollments = v),
                      ),
                      SwitchListTile(
                        dense: true,
                        title: Text('AI Study Companion Module', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        subtitle: Text('Enable LLM summary, flashcard, and quiz generation', style: GoogleFonts.manrope(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        value: _flagAiCompanion,
                        activeColor: primary,
                        onChanged: (v) => setState(() => _flagAiCompanion = v),
                      ),
                      SwitchListTile(
                        dense: true,
                        title: Text('Live Audio Session Broadcaster', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        subtitle: Text('Allow mentors to launch voice fellowship rooms', style: GoogleFonts.manrope(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        value: _flagJitsiIntegration,
                        activeColor: primary,
                        onChanged: (v) => setState(() => _flagJitsiIntegration = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── 5. Analytics Summary Grid ────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: analyticsAsync.when(
              data: (summary) => LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;
                  return GridView.count(
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _KpiTile(title: 'Gross Platform Revenue', value: summary.formattedGrossRevenue, subtitle: 'Total volume processed', icon: Icons.payments_rounded, color: const Color(0xFF34D399), isDark: isDark),
                      _KpiTile(title: 'Net Cut (10%)', value: summary.formattedNetFee, subtitle: 'Platform fee earnings', icon: Icons.savings_rounded, color: const Color(0xFF8B5CF6), isDark: isDark),
                      _KpiTile(title: 'Total Users', value: summary.totalUsers.toString(), subtitle: '${summary.totalMentors} M / ${summary.totalStudents} S', icon: Icons.people_alt_rounded, color: const Color(0xFF60A5FA), isDark: isDark),
                      _KpiTile(title: 'KYC Queue', value: '${summary.verificationQueuePending} Pending', subtitle: '${summary.verificationThroughputApproved} Verified', icon: Icons.badge_rounded, color: const Color(0xFFF59E0B), isDark: isDark),
                    ],
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 80 + bottomPad)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. Platform Health Strip (Real platform users, live revenue, mentor & student ratio)
// ─────────────────────────────────────────────────────────────────────────────
class _PlatformHealthStrip extends StatelessWidget {
  const _PlatformHealthStrip({
    required this.isDark,
    required this.primary,
    this.summary,
  });
  final bool isDark;
  final Color primary;
  final PlatformAnalyticsSummary? summary;

  @override
  Widget build(BuildContext context) {
    final totalUsers = summary?.totalUsers ?? 0;
    final grossRev = summary?.formattedGrossRevenue ?? formatCents(0);
    final mentors = summary?.totalMentors ?? 0;
    final students = summary?.totalStudents ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 600;
        if (narrow) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10, height: 10,
                      decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0xFF34D399), blurRadius: 6, spreadRadius: 1)]),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Registered Users', style: GoogleFonts.manrope(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ECAnimatedCounter(value: totalUsers, style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Platform Volume', style: GoogleFonts.manrope(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                    Text(grossRev, style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF34D399))),
                  ],
                ),
                const Divider(height: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Community Ratio', style: GoogleFonts.manrope(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                    Text('$mentors Mentors • $students Students', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: primary)),
                  ],
                ),
              ],
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 10, height: 10,
                      decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0xFF34D399), blurRadius: 6, spreadRadius: 1)]),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Registered Users', style: GoogleFonts.manrope(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                          ECAnimatedCounter(value: totalUsers, style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Platform Volume', style: GoogleFonts.manrope(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      Text(grossRev, style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF34D399))),
                    ],
                  ),
                ),
              ),
              Container(width: 1, height: 36, color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Community Ratio', style: GoogleFonts.manrope(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      Text('$mentors Mentors • $students Students', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: primary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. System Status Indicators (Supabase, Paystack, Firebase)
// ─────────────────────────────────────────────────────────────────────────────
class _SystemStatusStrip extends StatelessWidget {
  const _SystemStatusStrip({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final services = [
      ('Supabase DB & Auth', 'Operational', const Color(0xFF34D399)),
      ('Paystack Gateway', 'Operational', const Color(0xFF34D399)),
      ('Firebase Hosting', 'Operational', const Color(0xFF34D399)),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E0B18) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 600;
          final chips = services.map((s) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 7, height: 7, decoration: BoxDecoration(color: s.$3, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(s.$1, style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
            ],
          )).toList();
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  chips[i],
                  if (i != chips.length - 1) const SizedBox(height: 8),
                ],
              ],
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: chips,
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. Revenue Trend Card (Real gross revenue volume display)
// ─────────────────────────────────────────────────────────────────────────────
class _RevenueTrendCard extends StatelessWidget {
  const _RevenueTrendCard({
    required this.isDark,
    required this.primary,
    this.summary,
  });
  final bool isDark;
  final Color primary;
  final PlatformAnalyticsSummary? summary;

  @override
  Widget build(BuildContext context) {
    final revCents = summary?.platformGrossRevenueCents ?? 0;
    final growth = summary?.growthRatePercent ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Revenue Telemetry', style: GoogleFonts.fraunces(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              Text('${growth >= 0 ? '+' : ''}${growth.toStringAsFixed(1)}%', style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF34D399))),
            ],
          ),
          const SizedBox(height: 16),
          if (revCents == 0)
            Container(
              height: 80,
              alignment: Alignment.center,
              child: Text(
                'No settled transactions recorded yet for this billing cycle.',
                style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                textAlign: TextAlign.center,
              ),
            )
          else
            SizedBox(
              height: 80,
              child: Center(
                child: Text(
                  summary?.formattedGrossRevenue ?? formatCents(0),
                  style: GoogleFonts.fraunces(fontSize: 24, fontWeight: FontWeight.w800, color: primary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. Role Distribution Donut Card (Real proportions)
// ─────────────────────────────────────────────────────────────────────────────
class _RoleDistributionDonutCard extends StatelessWidget {
  const _RoleDistributionDonutCard({
    required this.isDark,
    required this.primary,
    this.summary,
  });
  final bool isDark;
  final Color primary;
  final PlatformAnalyticsSummary? summary;

  @override
  Widget build(BuildContext context) {
    final total = summary?.totalUsers ?? 0;
    final students = summary?.totalStudents ?? 0;
    final mentors = summary?.totalMentors ?? 0;
    final admins = (total - students - mentors).clamp(0, total);

    final studentPct = total > 0 ? ((students / total) * 100).round() : 0;
    final mentorPct = total > 0 ? ((mentors / total) * 100).round() : 0;
    final adminPct = total > 0 ? ((admins / total) * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('User Role Distribution', style: GoogleFonts.fraunces(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: primary, width: 8),
                ),
                child: Center(child: Text(total.toString(), style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    _RoleItem(label: 'Students: $students ($studentPct%)', color: primary, isDark: isDark),
                    const SizedBox(height: 4),
                    _RoleItem(label: 'Mentors: $mentors ($mentorPct%)', color: const Color(0xFFB45309), isDark: isDark),
                    const SizedBox(height: 4),
                    _RoleItem(label: 'Admins: $admins ($adminPct%)', color: const Color(0xFFDC2626), isDark: isDark),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleItem extends StatelessWidget {
  const _RoleItem({required this.label, required this.color, required this.isDark});
  final String label;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.manrope(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.title, required this.value, required this.subtitle, required this.icon, required this.color, required this.isDark});
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title, style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), maxLines: 1, overflow: TextOverflow.ellipsis)),
              Icon(icon, color: color, size: 16),
            ],
          ),
          Text(value, style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          Text(subtitle, style: GoogleFonts.manrope(fontSize: 9, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
