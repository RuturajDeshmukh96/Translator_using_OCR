// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../../providers/connectivity_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final connectivity = ref.watch(connectivityProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(AppStrings.settings, style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textSecondary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Offline Mode Info
          _SectionHeader(title: 'Offline Mode'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.offline_bolt_rounded,
                    color: AppColors.success, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fully Offline',
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.success)),
                      const SizedBox(height: 2),
                      Text(
                        'All processing happens on your device.\nNo internet required.',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Translation Model
          _SectionHeader(title: 'Translation Model'),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.download_rounded,
            title: 'Hindi→English Model',
            subtitle: connectivity.translationReady
                ? 'Downloaded ✓'
                : 'Tap to download (~30MB)',
            onTap: () {
              if (!connectivity.translationReady) {
                _downloadModel(context, ref);
              }
            },
          ),

          const SizedBox(height: 24),

          // Translation Settings
          _SectionHeader(title: 'Translation Settings'),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.language_rounded,
            title: AppStrings.defaultLanguage,
            subtitle: settings.defaultLanguage[0].toUpperCase() +
                settings.defaultLanguage.substring(1),
            onTap: () =>
                _showLanguageDialog(context, ref, settings.defaultLanguage),
          ),

          const SizedBox(height: 24),

          // App info
          _SectionHeader(title: 'App'),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: AppStrings.about,
            subtitle: 'Version 1.0.0 (Offline)',
            onTap: () => context.push('/about'),
          ),
        ],
      ),
    );
  }

  void _downloadModel(BuildContext context, WidgetRef ref) {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Model downloading is not supported on Web. Please use the Android app.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Downloading translation model... This needs internet once.'),
        duration: Duration(seconds: 3),
      ),
    );
    ref.read(connectivityProvider.notifier).downloadModels('nepali');
  }

  void _showLanguageDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text(AppStrings.defaultLanguage),
        children: [
          _RadioOption(
            label: 'Nepali (नेपाली)',
            value: 'nepali',
            groupValue: current,
            onChanged: (v) {
              ref.read(settingsProvider.notifier).setDefaultLanguage(v);
              Navigator.pop(ctx);
            },
          ),
          _RadioOption(
            label: 'Sinhala (සිංහල)',
            value: 'sinhala',
            groupValue: current,
            onChanged: (v) {
              ref.read(settingsProvider.notifier).setDefaultLanguage(v);
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.accentLabel,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppColors.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.body),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioOption extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _RadioOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      title: Text(label),
      value: value,
      groupValue: groupValue,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      activeColor: AppColors.accent,
    );
  }
}
