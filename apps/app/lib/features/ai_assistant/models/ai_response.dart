class AiCitation {
  final String lessonId;
  final String lessonTitle;
  final String chunkText;

  AiCitation({
    required this.lessonId,
    required this.lessonTitle,
    required this.chunkText,
  });

  factory AiCitation.fromJson(Map<String, dynamic> json) {
    return AiCitation(
      lessonId: (json['lessonId'] ?? json['lesson_id'] ?? '') as String,
      lessonTitle: (json['lessonTitle'] ?? json['lesson_title'] ?? 'Uploaded Teaching') as String,
      chunkText: (json['chunkText'] ?? json['chunk_text'] ?? '') as String,
    );
  }
}

class AiResponse {
  final String answer;
  final List<AiCitation> citations;
  final String mentorId;
  final bool grounded;

  AiResponse({
    required this.answer,
    required this.citations,
    required this.mentorId,
    required this.grounded,
  });

  factory AiResponse.fromJson(Map<String, dynamic> json) {
    return AiResponse(
      answer: json['answer'] as String? ?? 'No response generated.',
      citations: (json['citations'] as List? ?? [])
          .map((c) => AiCitation.fromJson(c as Map<String, dynamic>))
          .toList(),
      mentorId: (json['mentorId'] ?? json['mentor_id'] ?? '') as String,
      grounded: json['grounded'] as bool? ?? false,
    );
  }
}
