import '../../data/models/quiz_answer.dart';
import '../../data/models/summary_analysis_response.dart';

sealed class QuizState {
  const QuizState();
}

class QuizInitial extends QuizState {
  const QuizInitial();
}

class QuizInProgress extends QuizState {
  final int currentQuestionIndex;
  final List<int?> userAnswers;
  final int totalQuestions;

  const QuizInProgress({
    required this.currentQuestionIndex,
    required this.userAnswers,
    required this.totalQuestions,
  });

  int get answeredCount {
    return userAnswers.where((answer) => answer != null).length;
  }

  double get currentScore {
    if (answeredCount == 0) return 0;
    
    int correctCount = 0;
    for (int i = 0; i < currentQuestionIndex; i++) {
      if (userAnswers[i] != null) {
        correctCount++;
      }
    }
    return (correctCount / answeredCount * 100);
  }
}

class QuizCompleted extends QuizState {
  final SummaryAnalysisResponse result;
  final List<QuizAnswer> answers;
  final int correctCount;
  final int totalQuestions;
  final bool passed;
  final Duration timeTaken;

  const QuizCompleted({
    required this.result,
    required this.answers,
    required this.correctCount,
    required this.totalQuestions,
    required this.passed,
    required this.timeTaken,
  });

  double get percentage => (correctCount / totalQuestions * 100);
}
