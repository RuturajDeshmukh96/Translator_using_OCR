import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../local/ml/on_device_ocr_service.dart';
import '../local/ml/on_device_translation_service.dart';
import '../local/db/local_database.dart';

final translationRepositoryProvider = Provider<TranslationRepository>((ref) {
  return TranslationRepository();
});

class TranslationRepository {
  final OnDeviceOcrService _ocrService = OnDeviceOcrService();
  final OnDeviceTranslationService _translationService =
      OnDeviceTranslationService();
  final _uuid = const Uuid();

  /// Process a file entirely on-device: OCR → Translate → Save to history.
  Future<Map<String, dynamic>> processFileOnDevice({
    required List<int> fileBytes,
    required String fileName,
    required String sourceLanguage,
    required String fileType,
    void Function(String step)? onStepChanged,
  }) async {
    final stopwatch = Stopwatch()..start();

    // Step 1: OCR — extract text on-device
    onStepChanged?.call('extracting');
    final ocrResult = await _ocrService.extractText(
      imageBytes: fileBytes,
      fileName: fileName,
      sourceLanguage: sourceLanguage,
    );

    final extractedText = ocrResult['raw_text'] as String? ?? '';

    if (extractedText == 'WEB_DEMO_MODE') {
      return {
        'status': 'web_demo',
        'document_id': _uuid.v4(),
        'source_language': sourceLanguage,
        'file_type': fileType,
        'pages': [
          {
            'original_text': 'Tap here to enter the text you want to translate...',
            'translated_text': '',
            'is_demo': true,
          }
        ],
        'total_pages': 1,
        'total_processing_time_ms': stopwatch.elapsedMilliseconds,
      };
    }

    if (extractedText.trim().isEmpty) {
      return {
        'status': 'completed',
        'document_id': _uuid.v4(),
        'pages': [
          {
            'original_text': '',
            'translated_text': '',
            'error': ocrResult['error'] as String? ??
                'No text detected in the image. Please try a clearer image.',
          }
        ],
        'total_pages': 1,
        'total_processing_time_ms': stopwatch.elapsedMilliseconds,
      };
    }

    // Step 2a: Translate to English
    onStepChanged?.call('translating');
    final translationEn = await _translationService.translate(
      text: extractedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: 'english',
    );

    // Step 2b: Translate to Marathi (if source is not already Marathi)
    Map<String, dynamic> translationMr = {};
    if (sourceLanguage != 'marathi') {
      translationMr = await _translationService.translate(
        text: extractedText,
        sourceLanguage: sourceLanguage,
        targetLanguage: 'marathi',
      );
    }

    final translatedTextEn = translationEn['translated_text'] as String? ?? '';
    final translatedTextMr = translationMr['translated_text'] as String? ?? '';
    final translationError = translationEn['error'] as String?;

    if (translatedTextEn.isEmpty && translationError != null) {
      debugPrint('[Repository] Translation FAILED: $translationError');
      return {
        'status': 'failed',
        'document_id': _uuid.v4(),
        'pages': [
          {
            'original_text': extractedText,
            'translated_text': '',
            'translated_text_mr': '',
            'error': translationError,
          }
        ],
        'total_pages': 1,
        'total_processing_time_ms': stopwatch.elapsedMilliseconds,
      };
    }

    final finalTranslationEn = translatedTextEn.isEmpty ? extractedText : translatedTextEn;
    final finalTranslationMr = translatedTextMr.isEmpty ? '' : translatedTextMr;
    debugPrint('[Repository] Translation COMPLETED — EN: ok, MR: ${finalTranslationMr.isNotEmpty ? 'ok' : 'empty'}');

    stopwatch.stop();
    final totalTimeMs = stopwatch.elapsedMilliseconds;

    // Step 3: Save to local history
    onStepChanged?.call('saving');
    final historyId = _uuid.v4();
    await LocalDatabase.saveTranslation(
      historyId: historyId,
      sourceLanguage: sourceLanguage,
      originalText: extractedText,
      translatedText: finalTranslationEn,
      translatedTextMr: finalTranslationMr,
      confidence: (ocrResult['confidence'] as num?)?.toDouble() ?? 0.0,
      processingTimeMs: totalTimeMs,
      fileType: fileType,
    );

    return {
      'status': 'completed',
      'document_id': historyId,
      'source_language': sourceLanguage,
      'pages': [
        {
          'page_number': 1,
          'original_text': extractedText,
          'translated_text': finalTranslationEn,
          'translated_text_mr': finalTranslationMr,
          'ocr_confidence': ocrResult['confidence'],
          'ocr_engine': ocrResult['engine'],
        }
      ],
      'total_pages': 1,
      'total_processing_time_ms': totalTimeMs,
    };
  }

  /// Check health — always ready in offline mode.
  Future<Map<String, dynamic>> checkHealth() async {
    return {
      'status': 'healthy',
      'version': '1.0.0-offline',
      'ocr_ready': true,
      'translation_ready': true,
    };
  }

  /// Check if translation model is available.
  Future<bool> isModelDownloaded(String language) {
    return _translationService.isModelDownloaded(language);
  }

  /// Download translation model (requires internet, one-time).
  Future<bool> downloadModel(String language) {
    return _translationService.downloadModel(language);
  }

  /// Fetch history from local database.
  Future<Map<String, dynamic>> fetchHistory({
    int page = 1,
    int limit = 20,
    String? language,
    bool? starred,
  }) async {
    return await LocalDatabase.fetchHistory(
      page: page,
      limit: limit,
      language: language,
      starred: starred,
    );
  }

  /// Fetch a specific history detail from local database.
  Future<Map<String, dynamic>> fetchHistoryDetail(String historyId) async {
    final result = await LocalDatabase.fetchHistoryDetail(historyId);
    return result ?? {'error': 'Translation not found'};
  }

  /// Delete a history item from local database.
  Future<void> deleteHistory(String historyId) async {
    await LocalDatabase.deleteHistory(historyId);
  }

  /// Dispose services.
  Future<void> dispose() async {
    await _ocrService.dispose();
    await _translationService.dispose();
  }
}
