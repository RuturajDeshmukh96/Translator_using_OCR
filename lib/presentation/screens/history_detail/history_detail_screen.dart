import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/translation_repository.dart';

class HistoryDetailScreen extends ConsumerStatefulWidget {
  final String historyId;

  const HistoryDetailScreen({super.key, required this.historyId});

  @override
  ConsumerState<HistoryDetailScreen> createState() =>
      _HistoryDetailScreenState();
}

class _HistoryDetailScreenState
    extends ConsumerState<HistoryDetailScreen> {
  Map<String, dynamic>? _detail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final repo = ref.read(translationRepositoryProvider);
      final data = await repo.fetchHistoryDetail(widget.historyId);
      if (mounted) {
        setState(() {
          _detail = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Translation Detail', style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textSecondary),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_error!, style: AppTextStyles.bodySecondary),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDetail,
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }

    if (_detail == null) return const SizedBox.shrink();

    final pages = (_detail!['pages'] as List?) ?? [];
    final title = _detail!['title']?.toString() ?? 'Translation';
    final language = _detail!['source_language']?.toString() ?? '';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header info
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.language_rounded,
                      size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    '${language.isNotEmpty ? language[0].toUpperCase() + language.substring(1) : ''} → English',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.pages_rounded,
                      size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Text('${pages.length} page(s)',
                      style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Pages content
        ...pages.asMap().entries.map((entry) {
          final idx = entry.key;
          final page = entry.value as Map<String, dynamic>;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPageCard(idx + 1, page),
          );
        }),
      ],
    );
  }

  Widget _buildPageCard(int pageNum, Map<String, dynamic> page) {
    final original = page['original_text']?.toString() ?? '';
    final translated = page['translated_text']?.toString() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(13),
                topRight: Radius.circular(13),
              ),
            ),
            child: Text('Page $pageNum', style: AppTextStyles.labelMedium),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.originalText,
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.nepaliColor)),
                const SizedBox(height: 6),
                SelectableText(
                    original.isNotEmpty ? original : 'No text',
                    style: AppTextStyles.body),
                const SizedBox(height: 16),
                const Divider(color: AppColors.cardBorder),
                const SizedBox(height: 16),
                Text(AppStrings.translatedText,
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.accent)),
                const SizedBox(height: 6),
                SelectableText(
                    translated.isNotEmpty ? translated : 'No text',
                    style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
