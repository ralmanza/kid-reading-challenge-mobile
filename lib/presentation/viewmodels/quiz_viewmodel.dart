import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/analytics_service.dart';
import '../../data/models/suggested_question.dart';
import '../../data/models/summary_analysis_response.dart';
import 'quiz_state.dart';

/// ViewModel para manejar la lógica del quiz
/// 
/// Implementa el patrón MVVM manteniendo la lógica de negocio separada de la UI.
/// Gestiona el estado del quiz, respuestas del usuario, y tracking de tiempo.
class QuizViewModel extends StateNotifier<QuizState> {
  final SummaryAnalysisResponse _result;
  final List<SuggestedQuestion> _questions;
  final Map<int, int?> _userAnswers;
  final DateTime _quizStartTime;
  final Map<int, DateTime> _questionStartTimes;

  QuizViewModel({
    required SummaryAnalysisResponse result,
    required List<SuggestedQuestion> questions,
  })  : _result = result,
        _questions = _shuffleQuestions(questions),
        _userAnswers = {},
        _quizStartTime = DateTime.now(),
        _questionStartTimes = {},
        super(QuizInProgress(
          currentQuestionIndex: 0,
          totalQuestions: questions.length,
          userAnswers: {},
          result: result,
          questions: _shuffleQuestions(questions),
        )) {
    // Iniciar el timer para la primera pregunta
    _questionStartTimes[0] = DateTime.now();
  }

  /// Selecciona una respuesta para la pregunta actual
  void selectAnswer(int optionIndex) {
    final current = state as QuizInProgress;
    final currentQuestionIndex = current.currentQuestionIndex;
    
    // Guardar la respuesta
    _userAnswers[currentQuestionIndex] = optionIndex;

    // Analytics: Registrar respuesta seleccionada
    final isCorrect = optionIndex == _questions[currentQuestionIndex].correctAnswer;
    final timeToAnswer = _questionStartTimes[currentQuestionIndex] != null
        ? DateTime.now().difference(_questionStartTimes[currentQuestionIndex]!).inSeconds
        : null;
    
    AnalyticsService.instance.logQuizAnswerSelected(
      questionIndex: currentQuestionIndex,
      isCorrect: isCorrect,
      timeToAnswerSeconds: timeToAnswer,
    );

    // Actualizar estado
    state = QuizInProgress(
      currentQuestionIndex: currentQuestionIndex,
      totalQuestions: current.totalQuestions,
      userAnswers: Map.from(_userAnswers),
      result: _result,
      questions: _questions,
    );
  }

  /// Avanza a la siguiente pregunta o completa el quiz
  void nextQuestion() {
    final current = state as QuizInProgress;
    final currentAnswer = _userAnswers[current.currentQuestionIndex];

    if (currentAnswer == null) return;

    if (current.currentQuestionIndex < _questions.length - 1) {
      final nextIndex = current.currentQuestionIndex + 1;
      
      // Iniciar timer para la siguiente pregunta
      _questionStartTimes[nextIndex] = DateTime.now();
      
      state = QuizInProgress(
        currentQuestionIndex: nextIndex,
        totalQuestions: current.totalQuestions,
        userAnswers: Map.from(_userAnswers),
        result: _result,
        questions: _questions,
      );
    } else {
      _completeQuiz();
    }
  }

  /// Abandona el quiz sin completarlo
  void abandonQuiz() {
    final current = state as QuizInProgress;
    
    // Analytics: Quiz abandonado
    AnalyticsService.instance.logQuizAbandoned(
      currentQuestion: current.currentQuestionIndex,
      totalQuestions: _questions.length,
      answeredCount: _userAnswers.length,
    );
  }

  /// Completa el quiz y calcula el resultado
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
    final timeSpentSeconds = DateTime.now().difference(_quizStartTime).inSeconds;

    // Analytics: Quiz completado
    AnalyticsService.instance.logQuizCompleted(
      score: correctCount,
      totalQuestions: _questions.length,
      percentage: percentage,
      passed: passed,
      timeSpentSeconds: timeSpentSeconds,
    );

    state = QuizCompleted(
      result: _result,
      score: correctCount,
      totalQuestions: _questions.length,
      passed: passed,
    );
  }

  /// Mezcla las preguntas aleatoriamente
  static List<SuggestedQuestion> _shuffleQuestions(
    List<SuggestedQuestion> questions,
  ) {
    final shuffled = List<SuggestedQuestion>.from(questions);
    shuffled.shuffle();
    return shuffled;
  }
}
