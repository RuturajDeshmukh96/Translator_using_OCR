import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';
import '../../providers/translation_provider.dart';
import 'widgets/step_progress_indicator.dart';

class ProcessingScreen extends ConsumerStatefulWidget {
  const ProcessingScreen({super.key});

  @override
  ConsumerState<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends ConsumerState<ProcessingScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(translationProvider);

    // Navigate when done
    ref.listen(translationProvider, (prev, next) {
      if (next.step == TranslationStep.done && next.result != null) {
        context.go(RouteNames.result, extra: next.result!);
      }
    });

    // Safety check: if already done when building, navigate after frame
    if (state.step == TranslationStep.done && state.result != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(RouteNames.result, extra: state.result!);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated processing icon
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.08),
                ),
                child: Icon(
                  _getStepIcon(state.step),
                  size: 64,
                  color: state.step == TranslationStep.failed
                      ? AppColors.error
                      : AppColors.accent,
                ),
              )
                  .animate(
                    onPlay: (ctrl) {
                      if (state.step != TranslationStep.done &&
                          state.step != TranslationStep.failed) {
                        ctrl.repeat();
                      }
                    },
                  )
                  .rotate(
                    duration: 3.seconds,
                    begin: 0,
                    end: state.step == TranslationStep.done ||
                            state.step == TranslationStep.failed
                        ? 0
                        : 1,
                  ),

              const SizedBox(height: 32),

              Text(
                _getStepTitle(state),
                style: AppTextStyles.h2,
                textAlign: TextAlign.center,
              )
                  .animate(key: ValueKey(state.step))
                  .fadeIn()
                  .slideY(begin: 0.2),

              const SizedBox(height: 8),

              Text(
                _getStepSubtitle(state),
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Step progress
              StepProgressIndicator(currentStep: state.step),

              // Error state
              if (state.step == TranslationStep.failed) ...[
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    state.errorMessage ?? AppStrings.genericError,
                    style:
                        AppTextStyles.body.copyWith(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.read(translationProvider.notifier).reset();
                        context.go(RouteNames.home);
                      },
                      icon: const Icon(Icons.home_rounded),
                      label: const Text('Home'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(translationProvider.notifier).reset();
                        context.pop();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text(AppStrings.retry),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getStepIcon(TranslationStep step) => switch (step) {
        TranslationStep.processing => Icons.auto_fix_high_rounded,
        TranslationStep.extracting => Icons.document_scanner_rounded,
        TranslationStep.translating => Icons.translate_rounded,
        TranslationStep.saving => Icons.save_rounded,
        TranslationStep.done => Icons.check_circle_rounded,
        TranslationStep.failed => Icons.error_outline_rounded,
        _ => Icons.hourglass_empty_rounded,
      };

  String _getStepTitle(TranslationState state) => switch (state.step) {
        TranslationStep.processing => AppStrings.enhancing,
        TranslationStep.extracting => AppStrings.extracting,
        TranslationStep.translating => state.fileType == 'pdf'
            ? AppStrings.processingPdf
            : AppStrings.translating,
        TranslationStep.saving => AppStrings.saving,
        TranslationStep.done => AppStrings.complete,
        TranslationStep.failed => AppStrings.failed,
        _ => 'Initializing...',
      };

  String _getStepSubtitle(TranslationState state) => switch (state.step) {
        TranslationStep.processing =>
          'Preparing image for text extraction...',
        TranslationStep.extracting =>
          'Reading text on-device using ML Kit...',
        TranslationStep.translating => state.fileType == 'pdf'
            ? AppStrings.processingPdfDesc
            : 'Translating on-device, no internet needed...',
        TranslationStep.saving =>
          'Saving to local history...',
        TranslationStep.done => 'Your translation is ready!',
        TranslationStep.failed =>
          'Something went wrong. Please try again.',
        _ => '',
      };
}
