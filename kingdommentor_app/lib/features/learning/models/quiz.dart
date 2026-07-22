class QuizQuestionOption {
  final String id;
  final String text;

  QuizQuestionOption({required this.id, required this.text});

  factory QuizQuestionOption.fromJson(Map<String, dynamic> json) {
    return QuizQuestionOption(
      id: json['id'] as String,
      text: json['text'] as String? ?? '',
    );
  }
}

class QuizQuestion {
  final String id;
  final String quizId;
  final String questionText;
  final List<QuizQuestionOption> options;

  QuizQuestion({
    required this.id,
    required this.quizId,
    required this.questionText,
    required this.options,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>?) ?? [];
    return QuizQuestion(
      id: json['id'] as String,
      quizId: json['quiz_id'] as String,
      questionText: json['question_text'] as String? ?? '',
      options: rawOptions.map((o) => QuizQuestionOption.fromJson(o as Map<String, dynamic>)).toList(),
    );
  }
}

class Quiz {
  final String id;
  final String lessonId;
  final String title;
  final int passingScorePercentage;
  final int maxRetries;
  final List<QuizQuestion> questions;

  Quiz({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.passingScorePercentage,
    required this.maxRetries,
    required this.questions,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    final rawQuestions = (json['quiz_questions'] as List<dynamic>?) ?? [];
    return Quiz(
      id: json['id'] as String,
      lessonId: json['lesson_id'] as String,
      title: json['title'] as String? ?? '',
      passingScorePercentage: (json['passing_score_percentage'] as num?)?.toInt() ?? 70,
      maxRetries: (json['max_retries'] as num?)?.toInt() ?? 3,
      questions: rawQuestions.map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>)).toList(),
    );
  }
}
