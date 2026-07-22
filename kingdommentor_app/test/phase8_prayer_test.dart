import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_request.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_response.dart';

void main() {
  group('Phase 8 Prayer Room Unit Tests', () {
    test('PrayerRequest DB-Level Anonymity & JSON Parsing', () {
      final json = {
        'id': 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
        'author_id': null,
        'is_anonymous': true,
        'request_kind': 'prayer_request',
        'category': 'healing',
        'visibility': 'anonymousPublic',
        'title': 'Prayer for Divine Healing & Strength',
        'content': 'Please stand in agreement for complete restoration of health.',
        'intercessor_count': 12,
        'is_answered': false,
        'created_at': '2026-01-01T00:00:00.000Z',
      };

      final request = PrayerRequest.fromJson(json);
      expect(request.isAnonymous, true);
      expect(request.authorId, null);
      expect(request.category, PrayerCategory.healing);
      expect(request.intercessorCount, 12);
    });

    test('PrayerResponse JSON Parsing', () {
      final json = {
        'id': 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        'request_id': 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
        'mentor_id': '11111111-1111-1111-1111-111111111111',
        'scripture_reference': 'James 5:16',
        'prayer_content': 'The effective, fervent prayer of a righteous man avails much. Standing in faith with you!',
        'is_private_to_requester': false,
        'created_at': '2026-01-01T01:00:00.000Z',
      };

      final response = PrayerResponse.fromJson(json);
      expect(response.scriptureReference, 'James 5:16');
      expect(response.isPrivateToRequester, false);
    });
  });
}
