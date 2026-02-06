import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/suggested_question.dart';
import 'option_button.dart';

class QuestionCard extends StatelessWidget {
  final SuggestedQuestion question;
  final int? selectedOption;
  final Function(int) onOptionSelected;

  const QuestionCard({
    super.key,
    required this.question,
    required this.selectedOption,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question.question,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ...question.options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final isSelected = selectedOption == index;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OptionButton(
                text: option,
                isSelected: isSelected,
                onTap: () => onOptionSelected(index),
              ),
            );
          }),
        ],
      ),
    );
  }
}
