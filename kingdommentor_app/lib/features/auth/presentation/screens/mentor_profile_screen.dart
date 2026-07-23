import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/constants/enums.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';
import 'package:kingdommentor_app/features/auth/presentation/screens/role_switcher_widget.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_profile.dart';
import 'package:go_router/go_router.dart';

class MentorProfileScreen extends ConsumerWidget {
  const MentorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final mentorProfileAsync = ref.watch(currentMentorProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Kingdom Profile'),
        actions: [
          profileAsync.when(
            data: (profile) => profile != null ? RoleSwitcherWidget(profile: profile) : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return _buildGuestGuestView(context);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top User Header Card
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cardNavy,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.glassBorder, width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                gradient: AppTheme.goldGradient,
                                shape: BoxShape.circle,
                              ),
                              child: CircleAvatar(
                                radius: 36,
                                backgroundColor: AppTheme.surfaceNavy,
                                child: Text(
                                  profile.fullName.isNotEmpty ? profile.fullName[0].toUpperCase() : 'U',
                                  style: GoogleFonts.outfit(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryGold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        profile.fullName,
                                        style: GoogleFonts.outfit(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.textLight,
                                        ),
                                      ),
                                      if (profile.isMentor) ...[
                                        const SizedBox(width: 8),
                                        const Icon(Icons.verified, color: AppTheme.primaryGold, size: 22),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    profile.email,
                                    style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    children: profile.roles.map((role) {
                                      return Chip(
                                        backgroundColor: AppTheme.surfaceNavy,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        label: Text(
                                          role.displayName,
                                          style: const TextStyle(
                                            color: AppTheme.primaryGold,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Admin Dashboard Shortcut
                    if (profile.isAdmin) ...[
                      Card(
                        color: AppTheme.surfaceNavy,
                        child: ListTile(
                          leading: const Icon(Icons.admin_panel_settings, color: AppTheme.primaryGold, size: 32),
                          title: const Text('Admin Verification Queue', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Review and approve pending Kingdom Mentor applications'),
                          trailing: const Icon(Icons.chevron_right, color: AppTheme.primaryGold),
                          onTap: () => context.go('/admin/queue'),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Mentor Section / Upgrade Callout
                    mentorProfileAsync.when(
                      data: (mentor) {
                        if (mentor != null) {
                          return _buildMentorDetailsCard(mentor);
                        } else {
                          return _buildMentorApplyCallout(context);
                        }
                      },
                      loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
                      error: (err, _) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text('Error loading mentor data: $err'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildGuestGuestView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 700),
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: AppTheme.cardNavy,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppTheme.glassBorder, width: 1.5),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: AppTheme.primaryGold.withOpacity(0.4), blurRadius: 24),
                  ],
                ),
                child: const Icon(Icons.account_circle_outlined, size: 56, color: Colors.black),
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome to KingdomMentor',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.textLight),
              ),
              const SizedBox(height: 12),
              Text(
                'Sign in or create your free account to access your discipleship cohorts, watch curriculum lectures, earn certificates, and connect with mentors.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Sign In to Account'),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton(
                    onPressed: () => context.go('/signup'),
                    child: const Text('Create Free Account'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMentorDetailsCard(MentorProfile mentor) {
    final status = mentor.verificationStatus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  mentor.ministryName.isNotEmpty ? mentor.ministryName : 'Kingdom Ministry',
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status == VerificationStatus.verified 
                        ? AppTheme.successGreen.withOpacity(0.2) 
                        : (status == VerificationStatus.pending ? AppTheme.warningAmber.withOpacity(0.2) : AppTheme.errorRed.withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.displayName,
                    style: TextStyle(
                      color: status == VerificationStatus.verified 
                          ? AppTheme.successGreen 
                          : (status == VerificationStatus.pending ? AppTheme.warningAmber : AppTheme.errorRed),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${mentor.primaryTitle.displayName} · ${mentor.yearsInMinistry} Years in Ministry',
              style: GoogleFonts.inter(color: AppTheme.textLight, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              mentor.biography,
              style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5),
            ),
            if (status == VerificationStatus.pending) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.warningAmber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warningAmber.withOpacity(0.4), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.hourglass_top_rounded, color: AppTheme.warningAmber, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Application Under Review: Your Kingdom Mentor application is currently being reviewed by the Admin Council. You will be notified as soon as your verification status is updated.',
                        style: GoogleFonts.inter(color: AppTheme.warningAmber, fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (mentor.verificationRejectionReason != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorRed.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Rejection Reason: ${mentor.verificationRejectionReason}',
                  style: const TextStyle(color: AppTheme.errorRed, fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMentorApplyCallout(BuildContext context) {
    return Card(
      color: AppTheme.surfaceNavy,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.military_tech_outlined, size: 48, color: AppTheme.primaryGold),
            const SizedBox(height: 12),
            Text(
              'Called to Mentor Others?',
              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Apply to become a Verified Kingdom Mentor to launch mentorship cohorts, publish teachings, and disciple students worldwide.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.go('/mentor/apply'),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Apply for Mentor Verification'),
            ),
          ],
        ),
      ),
    );
  }
}
