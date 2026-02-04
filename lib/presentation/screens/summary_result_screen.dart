import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/summary_analysis_response.dart';
import '../providers/viewmodel_providers.dart';
import '../widgets/result_header.dart';
import '../widgets/expandable_section.dart';

class SummaryResultScreen extends ConsumerWidget {
  final SummaryAnalysisResponse result;

  const SummaryResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Resultado de Evaluación'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _handleBack(context, ref),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Contenido scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header con resultado aprobado/no aprobado
                    ResultHeader(result: result),
                    const SizedBox(height: 20),

                    // Fortalezas (expandible, colapsado)
                    ExpandableSection(
                      title: 'Fortalezas',
                      icon: Icons.emoji_events,
                      backgroundColor: AppColors.lightGreen,
                      iconColor: AppColors.success,
                      bulletIcon: Icons.check,
                      items: result.strengths,
                    ),

                    // Áreas de mejora (expandible, colapsado)
                    ExpandableSection(
                      title: 'Áreas de mejora',
                      icon: Icons.lightbulb_outline,
                      backgroundColor: AppColors.lightBlue,
                      iconColor: AppColors.brightBlue,
                      bulletIcon: Icons.arrow_upward,
                      items: result.areasToImprove,
                    ),

                    // Mensaje para el niñ@ (expandible, colapsado)
                    ExpandableSection(
                      title: 'Mensaje para el niñ@',
                      icon: Icons.chat_bubble,
                      backgroundColor: AppColors.lightPurple,
                      iconColor: AppColors.purple,
                      bulletIcon: Icons.circle,
                      items: result.feedbackForChild,
                    ),

                    // Mensaje para padres (expandible, colapsado)
                    ExpandableSection(
                      title: 'Mensaje para padres',
                      icon: Icons.family_restroom,
                      backgroundColor: AppColors.lightOrange,
                      iconColor: AppColors.orange,
                      bulletIcon: Icons.circle,
                      items: result.feedbackForParents,
                    ),

                    // Espacio extra para el botón fijo
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // Botón fijo en la parte inferior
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
                  onPressed: () => _handleBack(context, ref),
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
    );
  }

  void _handleBack(BuildContext context, WidgetRef ref) {
    // Resetear el estado del provider
    ref.read(validationViewModelProvider.notifier).reset();
    // Volver al screen anterior
    Navigator.of(context).pop();
  }
}
