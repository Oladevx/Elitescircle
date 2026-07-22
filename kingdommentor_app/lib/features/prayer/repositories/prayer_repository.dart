import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_request.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_response.dart';

class PrayerRepository {
  final SupabaseClient _supabase;

  PrayerRepository(this._supabase);

  // Stream Prayer Altar Requests via DB View (Preserving DB-Level Anonymity)
  Stream<List<PrayerRequest>> streamPrayerAltar({PrayerCategory? filterCategory}) {
    var query = _supabase.from('v_prayer_room_requests').stream(primaryKey: ['id']);

    return query.order('created_at', ascending: false).map((data) {
      final list = data.map((e) => PrayerRequest.fromJson(e)).toList();
      if (filterCategory != null) {
        return list.where((r) => r.category == filterCategory).toList();
      }
      return list;
    });
  }

  // Submit Prayer Request (RPC)
  Future<String> submitPrayerRequest({
    required String title,
    required String content,
    required PrayerCategory category,
    required PrayerVisibility visibility,
    required bool isAnonymous,
    required RequestKind requestKind,
    String? targetMentorId,
  }) async {
    final response = await _supabase.rpc('submit_prayer_request', params: {
      'p_title': title,
      'p_content': content,
      'p_category': category.toDbString(),
      'p_visibility': visibility.name,
      'p_is_anonymous': isAnonymous,
      'p_request_kind': requestKind == RequestKind.praiseReport ? 'praise_report' : 'prayer_request',
      'p_target_mentor_id': targetMentorId,
    });
    return response as String;
  }

  // Click Standing in Prayer Agreement (RPC)
  Future<int> clickStandingInPrayer(String requestId) async {
    final response = await _supabase.rpc('click_standing_in_prayer', params: {
      'p_request_id': requestId,
    });
    return (response as num).toInt();
  }

  // Submit Mentor Prayer Response (RPC)
  Future<String> respondToPrayerRequest({
    required String requestId,
    required String prayerContent,
    String? scriptureReference,
    required bool isPrivate,
  }) async {
    final response = await _supabase.rpc('respond_to_prayer_request', params: {
      'p_request_id': requestId,
      'p_scripture': scriptureReference,
      'p_content': prayerContent,
      'p_is_private': isPrivate,
    });
    return response as String;
  }

  // Mark Prayer Answered (RPC)
  Future<void> markPrayerAnswered(String requestId) async {
    await _supabase.rpc('mark_prayer_answered', params: {
      'p_request_id': requestId,
    });
  }
}
