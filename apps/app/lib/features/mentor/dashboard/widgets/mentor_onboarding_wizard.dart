import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Interactive 3-Step Guided Onboarding Wizard for Christian Mentors.
/// Replaces the empty dashboard state with clear action steps to launch a cohort.
class MentorOnboardingWizard extends StatelessWidget {
  const MentorOnboardingWizard({
    required this.isDark,
    required this.primary,
    this.isProfileComplete = true,
    this.hasCohorts = false,
    this.hasSharedLink = false,
    super.key,
  });

  final bool isDark;
  final Color primary;
  final bool isProfileComplete;
  final bool hasCohorts;
  final bool hasSharedLink;

  int get _completedSteps {
    int count = 0;
    if (isProfileComplete) count++;
    if (hasCohorts) count++;
    if (hasSharedLink) count++;
    return count;
  }

  void _copyInviteLink(BuildContext context) {
    Clipboard.setData(
      ClipboardData(text: AppConfig.inviteLinkUrl),
    );
    ECSnackbar.show(
      context,
      message: 'Cohort invitation link copied to clipboard!',
      type: ECSnackbarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final completionPct = _completedSteps / 3.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: primary.withValues(alpha: isDark ? 0.35 : 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: isDark ? 0.15 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Row ──────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppGradients.kingdomGold,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MENTOR LAUNCH CHECKLIST',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '3 Steps to Launch Your First Cohort',
                      style: GoogleFonts.fraunces(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppTheme.onBackgroundDark
                            : AppTheme.onBackgroundLight,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '$_completedSteps of 3 Done',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Progress Bar ────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: completionPct,
              backgroundColor: primary.withValues(alpha: isDark ? 0.15 : 0.08),
              color: primary,
              minHeight: 6,
            ),
          ),

          const SizedBox(height: 20),

          // ── Step 1: Profile & Bio ────────────────────────────────
          _WizardStepTile(
            stepNumber: 1,
            title: 'Complete Ministry Bio & Calling',
            subtitle:
                'Set your ministry title, theological focus, and character background for verification.',
            isComplete: isProfileComplete,
            actionLabel: isProfileComplete ? 'Review Profile' : 'Complete Bio',
            onAction: () => context.go(RouteNames.mentorProfile),
            isDark: isDark,
            primary: primary,
          ),

          const SizedBox(height: 12),

          // ── Step 2: Create First Cohort ──────────────────────────
          _WizardStepTile(
            stepNumber: 2,
            title: 'Create Your First Discipleship Cohort',
            subtitle:
                'Set your cohort title, meeting day & time, duration (4-12 weeks), and syllabus.',
            isComplete: hasCohorts,
            actionLabel: hasCohorts ? 'View Cohorts' : 'Create Cohort',
            onAction: () => context.go(RouteNames.mentorCohorts),
            isDark: isDark,
            primary: primary,
          ),

          const SizedBox(height: 12),

          // ── Step 3: Invite Disciples ─────────────────────────────
          _WizardStepTile(
            stepNumber: 3,
            title: 'Share Invitation Link with Disciples',
            subtitle:
                'Share your enrollment link with church members, network disciples, and study groups.',
            isComplete: hasSharedLink,
            actionLabel: 'Copy Link',
            onAction: () => _copyInviteLink(context),
            isDark: isDark,
            primary: primary,
          ),
        ],
      ),
    );
  }
}

class _WizardStepTile extends StatelessWidget {
  const _WizardStepTile({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.isComplete,
    required this.actionLabel,
    required this.onAction,
    required this.isDark,
    required this.primary,
  });

  final int stepNumber;
  final String title;
  final String subtitle;
  final bool isComplete;
  final String actionLabel;
  final VoidCallback onAction;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.backgroundDark.withValues(alpha: 0.6)
            : AppTheme.backgroundLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isComplete
              ? const Color(0xFF34D399).withValues(alpha: 0.4)
              : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step status indicator
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isComplete
                  ? const Color(0xFF34D399).withValues(alpha: 0.2)
                  : primary.withValues(alpha: isDark ? 0.15 : 0.08),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isComplete
                  ? const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF34D399),
                      size: 16,
                    )
                  : Text(
                      '$stepNumber',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppTheme.onBackgroundDark
                        : AppTheme.onBackgroundLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    height: 1.4,
                    color: isDark
                        ? AppTheme.onSurfaceDark
                        : AppTheme.onSurfaceLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ECButton(
            label: actionLabel,
            size: ECButtonSize.small,
            variant: isComplete
                ? ECButtonVariant.secondary
                : ECButtonVariant.primary,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
