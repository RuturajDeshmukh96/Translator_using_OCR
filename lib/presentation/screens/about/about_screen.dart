import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(AppStrings.about, style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textSecondary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 32),

          // App icon
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.accent, AppColors.secondary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.translate_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(AppStrings.appName, style: AppTextStyles.display),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text('Version 1.0.0', style: AppTextStyles.bodySecondary),
          ),

          const SizedBox(height: 32),

          // Description card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                Text(
                  '${AppStrings.appName} is an offline AI/ML text translation system that converts printed Nepali and Sinhala text into English. '
                  'It uses advanced OCR technology and machine learning models to process images and PDF documents entirely on your local network — '
                  'no cloud or internet connection required.',
                  style: AppTextStyles.body.copyWith(height: 1.7),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Features
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Features', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.camera_alt_rounded,
                  text: 'Camera & gallery image capture',
                ),
                _FeatureItem(
                  icon: Icons.picture_as_pdf_rounded,
                  text: 'Multi-page PDF document support',
                ),
                _FeatureItem(
                  icon: Icons.auto_awesome_rounded,
                  text: 'AI-powered OCR text extraction',
                ),
                _FeatureItem(
                  icon: Icons.translate_rounded,
                  text: 'Neural machine translation',
                ),
                _FeatureItem(
                  icon: Icons.wifi_off_rounded,
                  text: '100% offline / local network operation',
                ),
                _FeatureItem(
                  icon: Icons.history_rounded,
                  text: 'Translation history & export',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tech info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Technology', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                _InfoRow(label: 'Frontend', value: 'Flutter (Dart)'),
                _InfoRow(label: 'Backend', value: 'Python FastAPI'),
                _InfoRow(label: 'OCR', value: 'EasyOCR + Tesseract'),
                _InfoRow(label: 'Translation', value: 'Helsinki-NLP MarianMT'),
                _InfoRow(label: 'Languages', value: 'Nepali, Sinhala → English'),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: AppTextStyles.body),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.labelMedium),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.body),
          ),
        ],
      ),
    );
  }
}
