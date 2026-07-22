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

  // Disciple Assistant Chatbot API
  Future<AiMessage> askDiscipleAssistant(String question) async {
    final response = await http.post(
      Uri.parse('$_backendBaseUrl/api/v1/ai/disciple-assistant'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'question': question}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to get answer from Disciple Assistant');
    }

    final data = jsonDecode(response.body);
    return AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderRole: 'assistant',
      content: data['answer'] as String,
      scriptureCitations: (data['citations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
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
