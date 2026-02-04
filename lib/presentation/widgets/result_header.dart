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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: result.valid ? AppColors.lightGreen : AppColors.lightOrange,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: result.valid ? AppColors.success : AppColors.warning,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            result.valid ? Icons.check_circle : Icons.cancel,
            color: result.valid ? AppColors.success : AppColors.warning,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            result.valid ? '¡Aprobado!' : 'No Aprobado',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: result.valid ? AppColors.success : AppColors.warning,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
