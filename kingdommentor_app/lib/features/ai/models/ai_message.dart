class AiMessage {
  final String id;
  final String senderRole; // 'user' or 'assistant'
  final String content;
  final List<String> scriptureCitations;
  final DateTime createdAt;

  AiMessage({
    required this.id,
    required this.senderRole,
    required this.content,
    required this.scriptureCitations,
    required this.createdAt,
  });

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    return AiMessage(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      senderRole: json['sender_role'] as String? ?? 'assistant',
      content: json['content'] as String? ?? '',
      scriptureCitations: (json['scripture_citations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }
}
