import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/quiz_answer.dart';
import '../../data/models/suggested_question.dart';
import '../../data/models/summary_analysis_response.dart';
import 'quiz_state.dart';

class QuizViewModel extends StateNotifier<QuizState> {
  final SummaryAnalysisResponse _result;
  final List<SuggestedQuestion> _questions;
  final DateTime _startTime;
  final List<int?> _userAnswers;

  QuizViewModel({
    required SummaryAnalysisResponse result,
    required List<SuggestedQuestion> questions,
  })  : _result = result,
        _questions = _shuffleQuestions(questions),
        _startTime = DateTime.now(),
        _userAnswers = List.filled(questions.length, null),
        super(QuizInProgress(
          currentQuestionIndex: 0,
          userAnswers: List.filled(questions.length, null),
          totalQuestions: questions.length,
        ));

  void selectAnswer(int optionIndex) {
    final current = state as QuizInProgress;
    _userAnswers[current.currentQuestionIndex] = optionIndex;

    state = QuizInProgress(
      currentQuestionIndex: current.currentQuestionIndex,
      userAnswers: List.from(_userAnswers),
      totalQuestions: current.totalQuestions,
    );
  }

  void nextQuestion() {
    final current = state as QuizInProgress;
    final currentAnswer = _userAnswers[current.currentQuestionIndex];

    if (currentAnswer == null) return;

    if (current.currentQuestionIndex < _questions.length - 1) {
      state = QuizInProgress(
        currentQuestionIndex: current.currentQuestionIndex + 1,
        userAnswers: List.from(_userAnswers),
        totalQuestions: current.totalQuestions,
      );
    } else {
      _completeQuiz();
    }
  }

  void _completeQuiz() {
    final answers = <QuizAnswer>[];
    int correctCount = 0;

    for (int i = 0; i < _questions.length; i++) {
      final isCorrect = _userAnswers[i] == _questions[i].correctAnswer;
      if (isCorrect) correctCount++;

      answers.add(QuizAnswer(
        question: _questions[i].question,
        options: _questions[i].options,
        correctAnswer: _questions[i].correctAnswer,
        userAnswer: _userAnswers[i]!,
        isCorrect: isCorrect,
      ));
    }

    final percentage = (correctCount / _questions.length * 100);
    final passed = percentage >= 90;

    state = QuizCompleted(
      result: _result,
      answers: answers,
      correctCount: correctCount,
      totalQuestions: _questions.length,
      passed: passed,
      timeTaken: DateTime.now().difference(_startTime),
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
