import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/ai/models/ai_message.dart';
import 'package:kingdommentor_app/features/ai/models/sermon_search_result.dart';

void main() {
  group('Phase 13 AI Features Unit Tests', () {
    test('AiMessage JSON & Scripture Citation Parsing', () {
      final json = {
        'id': '80808080-8080-8080-8080-808080808080',
        'sender_role': 'assistant',
        'content': 'Do not fear, for I am with you; do not be dismayed, for I am your God.',
        'scripture_citations': ['Isaiah 41:10', 'Philippians 4:6-7'],
        'created_at': '2026-01-01T00:00:00.000Z',
      };

      final message = AiMessage.fromJson(json);
      expect(message.senderRole, 'assistant');
      expect(message.scriptureCitations.length, 2);
      expect(message.scriptureCitations.first, 'Isaiah 41:10');
    });

    test('SermonSearchResult Vector Match Parsing', () {
      final json = {
        'id': '90909090-9090-9090-9090-909090909090',
        'title': 'Walking in Prophetic Anointing & Authority',
        'excerpt': 'Faith requires standing in agreement with God\'s spoken decree...',
        'similarityScore': 0.92,
      };

      final result = SermonSearchResult.fromJson(json);
      expect(result.title, 'Walking in Prophetic Anointing & Authority');
      expect(result.similarityScore, 0.92);
    });
  });
}
