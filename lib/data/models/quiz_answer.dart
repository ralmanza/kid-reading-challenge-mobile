class QuizAnswer {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final int userAnswer;
  final bool isCorrect;

  const QuizAnswer({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.userAnswer,
    required this.isCorrect,
  });
}
