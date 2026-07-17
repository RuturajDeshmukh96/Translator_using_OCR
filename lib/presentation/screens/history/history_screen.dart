import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';
import '../../providers/history_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyProvider.notifier).loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(AppStrings.history, style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textSecondary),
        ),
        actions: [
          IconButton(
            onPressed: () => ref.read(historyProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded,
                color: AppColors.textSecondary),
          ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(HistoryState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }

    if (state.error != null && state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 56,
                color: AppColors.error.withValues(alpha: 0.7)),
            const SizedBox(height: 16),
            Text(state.error!, style: AppTextStyles.bodySecondary),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(historyProvider.notifier).refresh(),
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, size: 64,
                color: AppColors.textMuted.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(AppStrings.noHistory, style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text(AppStrings.noHistoryDesc,
                style: AppTextStyles.bodySecondary),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildInfoCard(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = state.items[index];
              return _HistoryItemCard(
                item: item,
                onTap: () {
                  context.push(
                    '${RouteNames.historyDetail}/${item['history_id']}',
                  );
                },
                onDelete: () => _confirmDelete(item['history_id'] as String),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.accent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.localStorageInfo,
              style: AppTextStyles.caption.copyWith(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String historyId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(historyProvider.notifier).deleteItem(historyId);
            },
            child: Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryItemCard({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final title = item['title']?.toString() ?? 'Translation';
    final preview = item['preview_text']?.toString() ?? '';
    final language = item['source_language']?.toString() ?? '';
    final createdAt = item['created_at']?.toString() ?? '';
    final isStarred = item['is_starred'] == true ||
        item['is_starred'] == 1;

    final langColor = language == 'sinhala'
        ? AppColors.sinhalaColor
        : AppColors.nepaliColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: langColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      language.isNotEmpty
                          ? language[0].toUpperCase() +
                              language.substring(1)
                          : '',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: langColor, fontSize: 10),
                    ),
                  ),
                  const Spacer(),
                  if (isStarred)
                    const Icon(Icons.star_rounded,
                        size: 16, color: AppColors.warning),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: onDelete,
                    child: Icon(Icons.delete_outline_rounded,
                        size: 18, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(title,
                  style: AppTextStyles.h3.copyWith(fontSize: 15),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(preview,
                    style: AppTextStyles.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 6),
              Text(createdAt,
                  style: AppTextStyles.labelSmall
                      .copyWith(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}
