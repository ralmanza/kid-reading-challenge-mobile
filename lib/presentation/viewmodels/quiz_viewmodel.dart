import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/suggested_question.dart';
import '../../data/models/summary_analysis_response.dart';
import 'quiz_state.dart';

class QuizViewModel extends StateNotifier<QuizState> {
  final SummaryAnalysisResponse _result;
  final List<SuggestedQuestion> _questions;
  final Map<int, int?> _userAnswers;

  QuizViewModel({
    required SummaryAnalysisResponse result,
    required List<SuggestedQuestion> questions,
  })  : _result = result,
        _questions = _shuffleQuestions(questions),
        _userAnswers = {},
        super(QuizInProgress(
          currentQuestionIndex: 0,
          totalQuestions: questions.length,
          userAnswers: {},
          result: result,
          questions: _shuffleQuestions(questions),
        ));

  void selectAnswer(int optionIndex) {
    final current = state as QuizInProgress;
    _userAnswers[current.currentQuestionIndex] = optionIndex;

    state = QuizInProgress(
      currentQuestionIndex: current.currentQuestionIndex,
      totalQuestions: current.totalQuestions,
      userAnswers: Map.from(_userAnswers),
      result: _result,
      questions: _questions,
    );
  }

  void nextQuestion() {
    final current = state as QuizInProgress;
    final currentAnswer = _userAnswers[current.currentQuestionIndex];

    if (currentAnswer == null) return;

    if (current.currentQuestionIndex < _questions.length - 1) {
      state = QuizInProgress(
        currentQuestionIndex: current.currentQuestionIndex + 1,
        totalQuestions: current.totalQuestions,
        userAnswers: Map.from(_userAnswers),
        result: _result,
        questions: _questions,
      );
    } else {
      _completeQuiz();
    }
  }

  void _completeQuiz() {
    int correctCount = 0;

    for (int i = 0; i < _questions.length; i++) {
      final userAnswer = _userAnswers[i];
      if (userAnswer != null && userAnswer == _questions[i].correctAnswer) {
        correctCount++;
      }
    }

    final percentage = (correctCount / _questions.length * 100);
    final passed = percentage >= 90;

    state = QuizCompleted(
      result: _result,
      score: correctCount,
      totalQuestions: _questions.length,
      passed: passed,
    );
  }

  static List<SuggestedQuestion> _shuffleQuestions(
    List<SuggestedQuestion> questions,
  ) {
    final shuffled = List<SuggestedQuestion>.from(questions);
    shuffled.shuffle();
    return shuffled;
  }
}
