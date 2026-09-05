class FlashcardItem {
  final String id;
  final String front;
  final String back;

  FlashcardItem({required this.id, required this.front, required this.back});

  factory FlashcardItem.fromJson(Map<String, dynamic> json) {
    return FlashcardItem(
      id: json['id'] as String? ?? '',
      front: json['front'] as String? ?? '',
      back: json['back'] as String? ?? '',
    );
  }
}

class QuizQuestionItem {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  QuizQuestionItem({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestionItem.fromJson(Map<String, dynamic> json) {
    return QuizQuestionItem(
      id: json['id'] as String? ?? '',
      question: json['question'] as String? ?? '',
      options: (json['options'] as List? ?? []).map((o) => o.toString()).toList(),
      correctIndex: (json['correctIndex'] ?? json['correct_index'] ?? 0) as int,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

class StudyMaterials {
  final String id;
  final String lessonId;
  final String mentorId;
  final String summaryText;
  final List<FlashcardItem> flashcards;
  final List<QuizQuestionItem> quizQuestions;

  StudyMaterials({
    required this.id,
    required this.lessonId,
    required this.mentorId,
    required this.summaryText,
    required this.flashcards,
    required this.quizQuestions,
  });

  factory StudyMaterials.fromJson(Map<String, dynamic> json) {
    return StudyMaterials(
      id: json['id'] as String? ?? '',
      lessonId: (json['lesson_id'] ?? json['lessonId'] ?? '') as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      summaryText: (json['summary_text'] ?? json['summaryText'] ?? '') as String,
      flashcards: (json['flashcards'] as List? ?? [])
          .map((f) => FlashcardItem.fromJson(f as Map<String, dynamic>))
          .toList(),
      quizQuestions: ((json['quiz_questions'] ?? json['quizQuestions'] as List? ?? []) as List)
          .map((q) => QuizQuestionItem.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}
