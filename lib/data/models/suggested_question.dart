/// Modelo para preguntas sugeridas por la API
class SuggestedQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String rationale;

  SuggestedQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.rationale,
  });

  factory SuggestedQuestion.fromJson(Map<String, dynamic> json) {
    return SuggestedQuestion(
      question: json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      correctAnswer: json['correctAnswer'] as int? ?? 0,
      rationale: json['rationale'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'rationale': rationale,
    };
  }
}
