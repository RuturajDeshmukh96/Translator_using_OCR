import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/translation_repository.dart';
import 'history_provider.dart';

enum TranslationStep {
  idle,
  processing,
  extracting,
  translating,
  saving,
  done,
  failed,
}

class TranslationState {
  final TranslationStep step;
  final String? errorMessage;
  final Map<String, dynamic>? result;
  final String? documentId;
  final String? fileType;

  const TranslationState({
    this.step = TranslationStep.idle,
    this.errorMessage,
    this.result,
    this.documentId,
    this.fileType,
  });

  TranslationState copyWith({
    TranslationStep? step,
    String? errorMessage,
    Map<String, dynamic>? result,
    String? documentId,
    String? fileType,
  }) {
    return TranslationState(
      step: step ?? this.step,
      errorMessage: errorMessage,
      result: result ?? this.result,
      documentId: documentId ?? this.documentId,
      fileType: fileType ?? this.fileType,
    );
  }
}

class TranslationNotifier extends StateNotifier<TranslationState> {
  final Ref _ref;
  final TranslationRepository _repository;

  TranslationNotifier(this._ref, this._repository) : super(const TranslationState());

  Future<void> processFile({
    required List<int> fileBytes,
    required String fileName,
    required String sourceLanguage,
    required String fileType,
  }) async {
    state = TranslationState(
      step: TranslationStep.processing,
      fileType: fileType,
    );

    try {
      // Process entirely on-device
      final result = await _repository.processFileOnDevice(
        fileBytes: fileBytes,
        fileName: fileName,
        sourceLanguage: sourceLanguage,
        fileType: fileType,
        onStepChanged: (step) {
          switch (step) {
            case 'extracting':
              state = state.copyWith(step: TranslationStep.extracting);
              break;
            case 'translating':
              state = state.copyWith(step: TranslationStep.translating);
              break;
            case 'saving':
              state = state.copyWith(step: TranslationStep.saving);
              break;
          }
        },
      );

      // Check if processing failed
      final pages = result['pages'] as List?;
      if (pages != null && pages.isNotEmpty) {
        final firstPage = pages[0] as Map<String, dynamic>;
        if (firstPage.containsKey('error') &&
            (firstPage['original_text']?.toString() ?? '').isEmpty) {
          state = state.copyWith(
            step: TranslationStep.failed,
            errorMessage: firstPage['error'] as String?,
          );
          return;
        }
      }

      state = state.copyWith(
        step: TranslationStep.done,
        result: result,
        documentId: result['document_id'] as String?,
      );

      // Refresh history provider to show new item on home/history screens
      _ref.read(historyProvider.notifier).refresh();
    } catch (e, stack) {
      debugPrint('PROCESSING ERROR: $e');
      debugPrint(stack.toString());
      state = state.copyWith(
        step: TranslationStep.failed,
        errorMessage: 'Processing Error: $e',
      );
    }
  }

  void reset() {
    state = const TranslationState();
  }
}

final translationProvider =
    StateNotifierProvider<TranslationNotifier, TranslationState>((ref) {
  return TranslationNotifier(ref, ref.read(translationRepositoryProvider));
});
