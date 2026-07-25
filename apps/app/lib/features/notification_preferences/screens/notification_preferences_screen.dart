import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/notification_preferences/models/notification_preference_item.dart';
import 'package:kingdom_mentor_app/features/notification_preferences/repositories/notification_preferences_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';

final notificationPreferencesProvider =
    FutureProvider<List<NotificationPreferenceItem>>((ref) async {
  final repo = NotificationPreferencesRepository();
  return repo.fetchPreferences();
});

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen> {
  List<NotificationPreferenceItem>? _items;
  bool _isSaving = false;

  Future<void> _savePreferences() async {
    if (_items == null) return;
    setState(() => _isSaving = true);

    try {
      final repo = NotificationPreferencesRepository();
      await repo.savePreferences(_items!);
      ref.invalidate(notificationPreferencesProvider);

      if (mounted) {
        ECSnackbar.show(
          context,
          message: '⚙️ Notification channel preferences saved! Transactional receipts remain protected.',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Failed to save preferences: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(notificationPreferencesProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.tune_rounded, size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Channel & Category Control',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Customize notification channels per category. Transactional notifications (payment receipts & security alerts) remain strictly protected.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),

            prefsAsync.when(
              data: (dataItems) {
                _items ??= dataItems;

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _items!.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final item = _items![index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: item.isMandatory
                              ? Colors.purple.shade300
                              : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                          width: item.isMandatory ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.categoryTitle,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                if (item.isMandatory)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.shade100,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.lock_rounded, size: 12, color: Colors.purple),
                                        SizedBox(width: 4),
                                        Text(
                                          'MANDATORY',
                                          style: TextStyle(
                                            color: Colors.purple,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // Channel Toggles Matrix
                            SwitchListTile(
                              dense: true,
                              title: const Text('In-App Notification Feed'),
                              value: item.channelInApp,
                              onChanged: item.isMandatory
                                  ? null
                                  : (val) => setState(() => item.channelInApp = val),
                            ),
                            SwitchListTile(
                              dense: true,
                              title: const Text('Email Receipts & Alerts'),
                              value: item.channelEmail,
                              onChanged: item.isMandatory
                                  ? null
                                  : (val) => setState(() => item.channelEmail = val),
                            ),
                            SwitchListTile(
                              dense: true,
                              title: const Text('Mobile FCM Push Notification'),
                              value: item.channelPush,
                              onChanged: (val) => setState(() => item.channelPush = val),
                            ),
                            SwitchListTile(
                              dense: true,
                              title: const Text('SMS Text Message Alert'),
                              value: item.channelSms,
                              onChanged: (val) => setState(() => item.channelSms = val),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading preferences: $err'),
            ),
            const SizedBox(height: AppSpacing.xl),

            ECButton(
              label: 'Save Notification Preferences',
              isLoading: _isSaving,
              onPressed: _savePreferences,
            ),
          ],
        ),
      ),
    );
  }
}
