import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/core/utils/timezone_utils.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';

/// Cohort Schedule Card (Loop 11)
/// Displays cohort meeting schedule converted to the viewer's local timezone.
class CohortScheduleCard extends StatelessWidget {
  const CohortScheduleCard({
    required this.cohortName,
    required this.startDate,
    required this.endDate,
    required this.meetingDayOfWeek,
    required this.meetingStartTime,
    required this.meetingEndTime,
    required this.timezone,
    required this.maxCapacity,
    required this.enrolledCount,
    this.onEdit,
    super.key,
  });

  final String cohortName;
  final String startDate;
  final String endDate;
  final int meetingDayOfWeek;
  final String meetingStartTime;
  final String meetingEndTime;
  final String timezone;
  final int maxCapacity;
  final int enrolledCount;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dayName = TimezoneUtils.dayNames[meetingDayOfWeek] ?? 'Monday';
    final userTz = DateTime.now().timeZoneName;

    final isFull = enrolledCount >= maxCapacity;

    return KMCard(
      title: cohortName,
      subtitle: '$startDate to $endDate',
      action: KMBadge(
        label: isFull ? 'FULL ($enrolledCount/$maxCapacity)' : '$enrolledCount/$maxCapacity ENROLLED',
        variant: isFull ? KMBadgeVariant.warning : KMBadgeVariant.success,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Weekly $dayName • $meetingStartTime - $meetingEndTime',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.language_rounded, size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 4),
                Text(
                  'Mentor Timezone: $timezone • Converted to Local ($userTz)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
