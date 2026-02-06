import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/suggested_question.dart';
import '../../data/models/summary_analysis_response.dart';
import '../viewmodels/quiz_state.dart';
import '../viewmodels/quiz_viewmodel.dart';
import '../widgets/quiz_progress_bar.dart';
import '../widgets/question_card.dart';
import 'summary_result_screen.dart';

final quizViewModelProvider =
    StateNotifierProvider.autoDispose<QuizViewModel, QuizState>((ref) {
  throw UnimplementedError();
});

class QuizScreen extends ConsumerWidget {
  final SummaryAnalysisResponse result;
  final List<SuggestedQuestion> questions;

  const QuizScreen({
    super.key,
    required this.result,
    required this.questions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProviderScope(
      overrides: [
        quizViewModelProvider.overrideWith(
          (ref) => QuizViewModel(
            result: result,
            questions: questions,
          ),
        ),
      ],
      child: _QuizScreenContent(questions: questions),
    );
  }
}

class _QuizScreenContent extends ConsumerWidget {
  final List<SuggestedQuestion> questions;
  
  const _QuizScreenContent({required this.questions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizViewModelProvider);

    ref.listen<QuizState>(quizViewModelProvider, (previous, next) {
      if (next is QuizCompleted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => SummaryResultScreen(
              result: next.result,
              quizPassed: next.passed,
            ),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Quiz de Comprensión'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitDialog(context),
        ),
      ),
      body: quizState is QuizInProgress
          ? _buildQuizView(context, ref, quizState)
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildQuizView(
    BuildContext context,
    WidgetRef ref,
    QuizInProgress state,
  ) {
    final question = questions[state.currentQuestionIndex];
    final selectedOption = state.userAnswers[state.currentQuestionIndex];
    
    int correctCount = 0;
    for (int i = 0; i < state.currentQuestionIndex; i++) {
      if (state.userAnswers[i] == questions[i].correctAnswer) {
        correctCount++;
      }
    }

    return Column(
      children: [
        QuizProgressBar(
          current: state.currentQuestionIndex + 1,
          total: state.totalQuestions,
          correctCount: correctCount,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: QuestionCard(
              question: question,
              selectedOption: selectedOption,
              onOptionSelected: (index) {
                ref.read(quizViewModelProvider.notifier).selectAnswer(index);
              },
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: selectedOption != null
                      ? () => ref.read(quizViewModelProvider.notifier).nextQuestion()
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    disabledBackgroundColor: AppColors.lightGray,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    state.currentQuestionIndex < state.totalQuestions - 1
                        ? 'Siguiente'
                        : 'Finalizar',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Necesitas 90% para aprobar',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir del quiz?'),
        content: const Text(
          'Si sales ahora, perderás tu progreso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}
