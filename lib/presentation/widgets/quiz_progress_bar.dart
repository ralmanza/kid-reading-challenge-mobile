import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class QuizProgressBar extends StatelessWidget {
  final int current;
  final int total;
  final int correctCount;

  const QuizProgressBar({
    super.key,
    required this.current,
    required this.total,
    required this.correctCount,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = current > 0 ? (correctCount / current * 100) : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      color: AppColors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pregunta $current de $total',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (current > 0)
                Row(
                  children: [
                    Text(
                      '${percentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'correcto',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: current / total,
              backgroundColor: AppColors.lightGray,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryGreen,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
