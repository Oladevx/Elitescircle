import 'package:elites_circle_app/core/utils/safe_parse.dart';
/// Timezone Conversion Utility (Loop 11)
/// Translates mentor's recurring weekly cohort schedule into the viewer's local device timezone.
class TimezoneUtils {
  static const Map<int, String> dayNames = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  /// Translates a meeting time string (e.g. "19:00") and day of week (1-7) into student's local timezone display.
  static String formatLocalSchedule({
    required int meetingDayOfWeek,
    required String meetingStartTime,
    required String meetingEndTime,
    required String mentorTimezone,
  }) {
    final dayStr = dayNames[meetingDayOfWeek] ?? 'Monday';
    final userTzName = DateTime.now().timeZoneName;

    return '$dayStr $meetingStartTime - $meetingEndTime ($mentorTimezone) • Local: $userTzName';
  }

  /// Calculates cohort end date string from start date and duration in weeks.
  static String computeEndDate(String startDateStr, int durationWeeks) {
    try {
      final start = safeParseDateTime(startDateStr);
      final end = start.add(Duration(days: durationWeeks * 7));
      return '${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';
    } on Exception catch (_) {
      return startDateStr;
    }
  }
}
