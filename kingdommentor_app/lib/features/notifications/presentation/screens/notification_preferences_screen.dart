import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/notifications/providers/notification_provider.dart';
import 'package:go_router/go_router.dart';

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends ConsumerState<NotificationPreferencesScreen> {
  bool _pushEnabled = true;
  bool _emailEnabled = true;
  bool _smsEnabled = false;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 700 : 450),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notification Channels & Alerts', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Configure how you receive live class alerts, booking reminders, and prayer responses.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Channels', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          value: _pushEnabled,
                          activeColor: AppTheme.primaryGold,
                          title: const Text('FCM Push Notifications'),
                          subtitle: const Text('Receive instant push alerts on mobile and web browsers.'),
                          onChanged: (val) => setState(() => _pushEnabled = val),
                        ),
                        const Divider(height: 24, color: Colors.white10),
                        SwitchListTile(
                          value: _emailEnabled,
                          activeColor: AppTheme.primaryGold,
                          title: const Text('Transactional Email Alerts'),
                          subtitle: const Text('Receive payment receipts and certificate PDFs in your inbox.'),
                          onChanged: (val) => setState(() => _emailEnabled = val),
                        ),
                        const Divider(height: 24, color: Colors.white10),
                        SwitchListTile(
                          value: _smsEnabled,
                          activeColor: AppTheme.primaryGold,
                          title: const Text('SMS Urgent Reminders'),
                          subtitle: const Text('Receive SMS text reminders 15 minutes before 1-on-1 consultations.'),
                          onChanged: (val) => setState(() => _smsEnabled = val),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  if (user == null) return;
                                  setState(() => _isSaving = true);

                                  try {
                                    final repo = ref.read(notificationRepositoryProvider);
                                    await repo.savePreferences(
                                      userId: user.id,
                                      pushEnabled: _pushEnabled,
                                      emailEnabled: _emailEnabled,
                                      smsEnabled: _smsEnabled,
                                    );

                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Notification preferences saved!'), backgroundColor: AppTheme.successGreen),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
                                      );
                                    }
                                  } finally {
                                    if (mounted) setState(() => _isSaving = false);
                                  }
                                },
                          child: _isSaving
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                              : const Text('Save Preferences'),
                        ),
                      ],
                    ),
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
