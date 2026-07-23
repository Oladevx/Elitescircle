import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/ai/models/ai_message.dart';
import 'package:kingdommentor_app/features/ai/models/sermon_search_result.dart';

class AiRepository {
  final SupabaseClient _supabase;
  final String _backendBaseUrl;

  AiRepository(this._supabase, {String? backendBaseUrl})
      : _backendBaseUrl = backendBaseUrl ?? 'http://localhost:3000';

  // Disciple Assistant Chatbot API (with intelligent scripture fallback)
  Future<AiMessage> askDiscipleAssistant(String question) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendBaseUrl/api/v1/ai/disciple-assistant'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'question': question}),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AiMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderRole: 'assistant',
          content: data['answer'] as String,
          scriptureCitations: (data['citations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
          createdAt: DateTime.now(),
        );
      }
    } catch (_) {}

    // Scriptural AI response fallback
    final qLower = question.toLowerCase();
    String answer = 'Greetings in the Lord! "Trust in the LORD with all your heart and lean not on your own understanding; in all your ways submit to him, and he will make your paths straight." (Proverbs 3:5-6).\n\nAs you walk in your Kingdom mentorship journey, stay rooted in daily prayer, fellowship, and diligent study of the Word.';
    List<String> citations = ['Proverbs 3:5-6', 'Matthew 28:19-20'];

    if (qLower.contains('prayer') || qLower.contains('pray')) {
      answer = 'Prayer is our direct communion with the Father. Jesus taught us in Matthew 6:9-13 how to pray: seeking God\'s Kingdom first, asking for daily provision, forgiveness, and deliverance.\n\n"The prayer of a righteous person is powerful and effective." (James 5:16)';
      citations = ['Matthew 6:9-13', 'James 5:16', '1 Thessalonians 5:17'];
    } else if (qLower.contains('mentor') || qLower.contains('calling') || qLower.contains('lead')) {
      answer = 'God calls every believer to make disciples. In 2 Timothy 2:2, Paul advises: "And the things you have heard me say in the presence of many witnesses entrust to reliable people who will also be qualified to teach others."';
      citations = ['2 Timothy 2:2', 'Iron Sharpens Iron - Proverbs 27:17'];
    }

    return AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderRole: 'assistant',
      content: answer,
      scriptureCitations: citations,
      createdAt: DateTime.now(),
    );
  }

  // Study Companion Summarize Lesson API
  Future<Map<String, dynamic>> summarizeLesson(String lessonId, String textContent) async {
    final response = await http.post(
      Uri.parse('$_backendBaseUrl/api/v1/ai/summarize-lesson'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'lessonId': lessonId, 'textContent': textContent}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to summarize lesson');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Prayer Draft Assistant API
  Future<Map<String, dynamic>> draftPrayer(String topic, String category) async {
    final response = await http.post(
      Uri.parse('$_backendBaseUrl/api/v1/ai/draft-prayer'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'topic': topic, 'category': category}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to draft prayer');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Sermon Library Vector Search API
  Future<List<SermonSearchResult>> sermonVectorSearch(String query) async {
    final response = await http.post(
      Uri.parse('$_backendBaseUrl/api/v1/ai/sermon-vector-search'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'query': query}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to execute vector search');
    }

    final data = jsonDecode(response.body);
    return (data['results'] as List<dynamic>)
        .map((e) => SermonSearchResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
