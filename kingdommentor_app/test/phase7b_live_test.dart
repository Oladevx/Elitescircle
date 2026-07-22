import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/live/models/live_session.dart';

void main() {
  group('Phase 7B Live Sessions Unit Tests', () {
    test('LiveSession JSON parsing and room generation', () {
      final json = {
        'id': '99999999-9999-9999-9999-999999999999',
        'program_id': '22222222-2222-2222-2222-222222222222',
        'host_mentor_id': '11111111-1111-1111-1111-111111111111',
        'session_type': 'cohort_class',
        'title': 'Prophetic Intercession Masterclass Live',
        'room_name': 'KM_Room_a8f9c01b2e3d4f56',
        'scheduled_start_time': '2026-01-01T14:00:00.000Z',
        'status': 'live',
        'fallback_meeting_url': 'https://zoom.us/j/123456789',
      };

      final session = LiveSession.fromJson(json);
      expect(session.roomName, 'KM_Room_a8f9c01b2e3d4f56');
      expect(session.status, LiveSessionStatus.live);
      expect(session.fallbackMeetingUrl, 'https://zoom.us/j/123456789');
    });
  });
}
