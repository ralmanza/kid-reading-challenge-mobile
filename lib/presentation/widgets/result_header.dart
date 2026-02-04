import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/summary_analysis_response.dart';

class ResultHeader extends StatelessWidget {
  final SummaryAnalysisResponse result;

  const ResultHeader({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isApproved = result.valid;
    final backgroundColor = isApproved ? AppColors.lightGreen : AppColors.lightRed;
    final borderColor = isApproved ? AppColors.success : AppColors.error;
    final textColor = isApproved ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '📚',
                style: TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  result.bookTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),

          if (result.bookAuthor != null && result.bookAuthor!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'por ${result.bookAuthor}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: textColor.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic,
                  ),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 20),

          // Ícono de resultado
          Icon(
            isApproved ? Icons.check_circle : Icons.cancel,
            color: textColor,
            size: 64,
          ),

          const SizedBox(height: 12),

          // Estado (Aprobado/No Aprobado)
          Text(
            isApproved ? '¡Aprobado!' : 'No Aprobado',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 12),

          // Nivel de confianza
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 18,
                  color: textColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'Nivel de comprensión: ${result.comprehensionLevel} %',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
