import '../../data/models/summary_analysis_response.dart';
import '../../data/models/suggested_question.dart';

sealed class QuizState {
  const QuizState();
}

class QuizInitial extends QuizState {
  const QuizInitial();
}

class QuizInProgress extends QuizState {
  final int currentQuestionIndex;
  final int totalQuestions;
  final Map<int, int?> userAnswers;
  final SummaryAnalysisResponse result;
  final List<SuggestedQuestion> questions;

  const QuizInProgress({
    required this.currentQuestionIndex,
    required this.totalQuestions,
    required this.userAnswers,
    required this.result,
    required this.questions,
  });

  int get correctCount {
    int count = 0;
    for (int i = 0; i < currentQuestionIndex; i++) {
      final userAnswer = userAnswers[i];
      if (userAnswer != null && userAnswer == questions[i].correctAnswer) {
        count++;
      }
    }
    return count;
  }

  QuizInProgress copyWith({
    int? currentQuestionIndex,
    Map<int, int?>? userAnswers,
  }) {
    return QuizInProgress(
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      totalQuestions: totalQuestions,
      userAnswers: userAnswers ?? this.userAnswers,
      result: result,
      questions: questions,
    );
  }
}

class QuizCompleted extends QuizState {
  final SummaryAnalysisResponse result;
  final int score;
  final int totalQuestions;
  final bool passed;

  const QuizCompleted({
    required this.result,
    required this.score,
    required this.totalQuestions,
    required this.passed,
  });

  double get percentage => (score / totalQuestions * 100);
}
