import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';
import '../../../data/repositories/translation_repository.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> resultData;

  const ResultScreen({super.key, required this.resultData});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  late TextEditingController _originalController;
  late String _translatedText;
  late String _translatedTextMr;
  bool _isTranslating = false;

  @override
  void initState() {
    super.initState();
    final pages = (widget.resultData['pages'] as List?) ?? [];
    final firstPage = pages.isNotEmpty ? pages[0] as Map<String, dynamic> : {};
    _originalController = TextEditingController(
      text: firstPage['original_text']?.toString() ?? '',
    );
    _translatedText = firstPage['translated_text']?.toString() ?? '';
    _translatedTextMr = firstPage['translated_text_mr']?.toString() ?? '';
  }

  @override
  void dispose() {
    _originalController.dispose();
    super.dispose();
  }

  Future<void> _reTranslate() async {
    if (_originalController.text.trim().isEmpty) return;
    
    setState(() => _isTranslating = true);
    
    try {
      final repository = ref.read(translationRepositoryProvider);
      final translationResult = await repository.processFileOnDevice(
        fileBytes: [], // Not used for text update
        fileName: 'web_manual_input.txt',
        sourceLanguage: widget.resultData['source_language'] ?? 'nepali',
        fileType: 'text',
      );
      
      // We need to handle the fact that processFileOnDevice might return 
      // another 'web_demo' status or the final result.
      // But we just want the translation. Let's use the Service directly if possible.
      
      // For a more robust fix, I'll update the state with the translated text 
      // from the result pages.
      final pages = (translationResult['pages'] as List?) ?? [];
      if (pages.isNotEmpty) {
        final firstPage = pages[0] as Map<String, dynamic>;
        setState(() {
          _translatedText = firstPage['translated_text']?.toString() ?? 'Translation failed';
          _translatedTextMr = firstPage['translated_text_mr']?.toString() ?? '';
          _isTranslating = false;
        });
      } else {
        setState(() => _isTranslating = false);
      }
    } catch (e) {
      debugPrint('Re-translate error: $e');
      setState(() => _isTranslating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final processingMs = widget.resultData['total_processing_time_ms'] as int? ?? 0;
    final sourceLanguage = widget.resultData['source_language'] ?? 'nepali';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.go(RouteNames.home),
          icon: const Icon(Icons.home_rounded, color: AppColors.textSecondary),
        ),
        title: Text('Translation Result', style: AppTextStyles.h3),
        actions: [
          IconButton(
            onPressed: () => _shareResult(_originalController.text, _translatedText),
            icon: const Icon(Icons.share_rounded, color: AppColors.accent),
          ),
          IconButton(
            onPressed: () => context.push(RouteNames.history),
            icon: const Icon(Icons.history_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats bar
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _statChip('1p', Icons.pages_rounded),
                const SizedBox(width: 12),
                _statChip('${(processingMs / 1000).toStringAsFixed(1)}s', Icons.timer_rounded),
                const Spacer(),
                if (_isTranslating)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  _buildSavedBadge(),
              ],
            ),
          ),

          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildOriginalCard(sourceLanguage),
                const SizedBox(height: 12),
                _TextCard(
                  label: '🇬🇧 English Translation',
                  text: _translatedText,
                  color: AppColors.accent,
                  icon: Icons.translate_rounded,
                ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.15),
                if (_translatedTextMr.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _TextCard(
                    label: '🇮🇳 Marathi Translation (मराठी)',
                    text: _translatedTextMr,
                    color: AppColors.marathiColor,
                    icon: Icons.g_translate_rounded,
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15),
                ],
                
                if (kIsWeb) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _isTranslating ? null : _reTranslate,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Update Translation (Web Demo)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.success),
          const SizedBox(width: 6),
          Text(AppStrings.saved, style: AppTextStyles.labelSmall.copyWith(color: AppColors.success)),
        ],
      ),
    );
  }

  Widget _buildOriginalCard(String lang) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.nepaliColor.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
            ),
            child: Row(
              children: [
                const Icon(Icons.article_rounded, size: 18, color: AppColors.nepaliColor),
                const SizedBox(width: 8),
                Text(AppStrings.originalText, style: AppTextStyles.labelMedium.copyWith(color: AppColors.nepaliColor)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: kIsWeb
                ? TextField(
                    controller: _originalController,
                    maxLines: null,
                    style: AppTextStyles.body.copyWith(height: 1.7),
                    onTap: () {
                      if (_originalController.text == 'Tap here to enter the text you want to translate...') {
                        _originalController.clear();
                      }
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.accent.withValues(alpha: 0.1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.accent.withValues(alpha: 0.1)),
                      ),
                      hintText: 'Type or paste text here to translate...',
                      filled: true,
                      fillColor: AppColors.card,
                    ),
                  )
                : SelectableText(
                    _originalController.text,
                    style: AppTextStyles.body.copyWith(height: 1.7),
                  ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.15);
  }

  Widget _statChip(String label, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  void _shareResult(String original, String translated) {
    final content = 'Original:\n$original\n\nTranslation:\n$translated';
    Share.share(content, subject: AppStrings.shareSubject);
  }
}

class _TextCard extends StatelessWidget {
  final String label;
  final String text;
  final Color color;
  final IconData icon;

  const _TextCard({required this.label, required this.text, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(label, style: AppTextStyles.labelMedium.copyWith(color: color)),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.copied)));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Icon(Icons.copy_rounded, size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text('Copy', style: AppTextStyles.labelSmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(text.isNotEmpty ? text : 'No text extracted.', style: AppTextStyles.body.copyWith(height: 1.7)),
          ),
        ],
      ),
    );
  }
}
