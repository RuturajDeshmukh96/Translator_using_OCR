import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../providers/translation_provider.dart';

class StepProgressIndicator extends StatelessWidget {
  final TranslationStep currentStep;

  const StepProgressIndicator({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepData('Process', TranslationStep.processing),
      _StepData('Extract', TranslationStep.extracting),
      _StepData('Translate', TranslationStep.translating),
      _StepData('Done', TranslationStep.done),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final stepIndex = index ~/ 2;
          final isCompleted = _isStepCompleted(steps[stepIndex].step);
          return Container(
            width: 28,
            height: 2,
            color: isCompleted ? AppColors.accent : AppColors.cardBorder,
          );
        }

        final stepIndex = index ~/ 2;
        final step = steps[stepIndex];
        final isActive = _isStepActive(step.step);
        final isCompleted = _isStepCompleted(step.step);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? AppColors.accent
                    : isActive
                        ? AppColors.accent.withValues(alpha: 0.2)
                        : AppColors.surfaceLight,
                border: Border.all(
                  color: isActive || isCompleted
                      ? AppColors.accent
                      : AppColors.cardBorder,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check_rounded,
                      size: 16, color: Colors.white)
                  : isActive
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        )
                      : null,
            ),
            const SizedBox(height: 6),
            Text(
              step.label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isActive || isCompleted
                    ? AppColors.accent
                    : AppColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        );
      }),
    );
  }

  bool _isStepActive(TranslationStep step) {
    return currentStep == step;
  }

  bool _isStepCompleted(TranslationStep step) {
    const order = [
      TranslationStep.processing,
      TranslationStep.extracting,
      TranslationStep.translating,
      TranslationStep.done,
    ];
    final currentIndex = order.indexOf(currentStep);
    final stepIndex = order.indexOf(step);
    if (currentIndex == -1 || stepIndex == -1) return false;
    return stepIndex < currentIndex;
  }
}

class _StepData {
  final String label;
  final TranslationStep step;

  const _StepData(this.label, this.step);
}
