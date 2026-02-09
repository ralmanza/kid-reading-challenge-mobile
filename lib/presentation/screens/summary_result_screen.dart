import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/analytics_service.dart';
import '../../data/models/summary_analysis_response.dart';
import '../providers/viewmodel_providers.dart';
import '../widgets/result_header.dart';
import '../widgets/expandable_section.dart';
import '../widgets/confetti_overlay.dart';

class SummaryResultScreen extends ConsumerStatefulWidget {
  final SummaryAnalysisResponse result;
  final bool? quizPassed;
  final String bookTitle;
  final int photoCount;
  final int? quizScore;
  final int? totalQuestions;

  const SummaryResultScreen({
    super.key,
    required this.result,
    this.quizPassed,
    required this.bookTitle,
    required this.photoCount,
    this.quizScore,
    this.totalQuestions,
  });

  @override
  ConsumerState<SummaryResultScreen> createState() => _SummaryResultScreenState();
}

class _SummaryResultScreenState extends ConsumerState<SummaryResultScreen> {
  bool _analyticsLogged = false;

  @override
  void initState() {
    super.initState();
    _logValidationResult();
  }

  void _logValidationResult() {
    if (!_analyticsLogged) {
      _analyticsLogged = true;
      
      final approved = widget.quizPassed ?? widget.result.readingVerified;
      
      AnalyticsService.instance.logValidationResult(
        approved: approved,
        hasQuiz: widget.quizPassed != null,
        quizScore: widget.quizScore,
        totalQuestions: widget.totalQuestions,
        bookTitle: widget.bookTitle,
        photoCount: widget.photoCount,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Resultado de Evaluación'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _handleBack(context),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ResultHeader(result: widget.result),
                        const SizedBox(height: 20),

                        ExpandableSection(
                          title: 'Fortalezas',
                          icon: Icons.emoji_events,
                          backgroundColor: AppColors.lightGreen,
                          iconColor: AppColors.success,
                          bulletIcon: Icons.check,
                          items: widget.result.strengths,
                        ),

                        ExpandableSection(
                          title: 'Áreas de mejora',
                          icon: Icons.lightbulb_outline,
                          backgroundColor: AppColors.lightBlue,
                          iconColor: AppColors.brightBlue,
                          bulletIcon: Icons.arrow_upward,
                          items: widget.result.areasToImprove,
                        ),

                        ExpandableSection(
                          title: 'Mensaje para el niñ@',
                          icon: Icons.chat_bubble,
                          backgroundColor: AppColors.lightPurple,
                          iconColor: AppColors.purple,
                          bulletIcon: Icons.circle,
                          items: widget.result.feedbackForChild,
                        ),

                        ExpandableSection(
                          title: 'Mensaje para padres',
                          icon: Icons.family_restroom,
                          backgroundColor: AppColors.lightOrange,
                          iconColor: AppColors.orange,
                          bulletIcon: Icons.circle,
                          items: widget.result.feedbackForParents,
                        ),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _handleBack(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Intentar de nuevo',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // CONFETTI OVERLAY - Should be on top
          if (widget.quizPassed == true) 
            const ConfettiOverlay(),
        ],
      ),
    );
  }

  void _handleBack(BuildContext context) {
    ref.read(validationViewModelProvider.notifier).reset();
    Navigator.of(context).pop();
  }
}
