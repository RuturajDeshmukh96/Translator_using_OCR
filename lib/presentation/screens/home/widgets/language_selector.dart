import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class LanguageSelector extends StatelessWidget {
  final String selectedLanguage;
  final ValueChanged<String> onChanged;

  const LanguageSelector({
    super.key,
    required this.selectedLanguage,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _LanguageChip(
            label: 'Nepali',
            sublabel: 'नेपाली',
            isSelected: selectedLanguage == 'nepali',
            color: AppColors.nepaliColor,
            onTap: () => onChanged('nepali'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _LanguageChip(
            label: 'Sri Lanka',
            sublabel: 'සිංහල',
            isSelected: selectedLanguage == 'srilanka',
            color: AppColors.sinhalaColor,
            onTap: () => onChanged('srilanka'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _LanguageChip(
            label: 'Marathi',
            sublabel: 'मराठी',
            isSelected: selectedLanguage == 'marathi',
            color: AppColors.marathiColor,
            onTap: () => onChanged('marathi'),
          ),
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final String label;
  final String sublabel;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _LanguageChip({
    required this.label,
    required this.sublabel,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.12)
              : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.5)
                : AppColors.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? color : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 14,
                    color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
                Text(
                  sublabel,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: isSelected ? color : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
