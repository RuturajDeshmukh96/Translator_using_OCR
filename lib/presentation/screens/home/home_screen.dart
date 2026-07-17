import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';
import 'widgets/upload_card.dart';
import 'widgets/language_selector.dart';
import 'widgets/server_status_badge.dart';
import 'widgets/recent_history_strip.dart';
import '../../providers/history_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load history on startup to populate RecentHistoryStrip
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyProvider.notifier).loadHistory();
    });
  }

  String _selectedLanguage = 'nepali';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(child: _buildHeader()),

            // Language Selector
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: LanguageSelector(
                  selectedLanguage: _selectedLanguage,
                  onChanged: (lang) =>
                      setState(() => _selectedLanguage = lang),
                ),
              ),
            ),

            // Upload cards
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  UploadCard(
                    title: AppStrings.cameraScan,
                    subtitle: AppStrings.cameraScanDesc,
                    icon: Icons.camera_alt_rounded,
                    accentColor: AppColors.accent,
                    onTap: () => context.push(
                      RouteNames.camera,
                      extra: {'language': _selectedLanguage},
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 100.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 12),
                  UploadCard(
                    title: AppStrings.uploadImage,
                    subtitle: AppStrings.uploadImageDesc,
                    icon: Icons.image_rounded,
                    accentColor: AppColors.secondary,
                    onTap: () => context.push(
                      RouteNames.imageUpload,
                      extra: {'language': _selectedLanguage},
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 12),
                  UploadCard(
                    title: AppStrings.uploadPdf,
                    subtitle: AppStrings.uploadPdfDesc,
                    icon: Icons.picture_as_pdf_rounded,
                    accentColor: const Color(0xFFFF6B6B),
                    onTap: () => context.push(
                      RouteNames.pdfUpload,
                      extra: {'language': _selectedLanguage},
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 24),
                  const RecentHistoryStrip(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.appName, style: AppTextStyles.h1),
                const SizedBox(height: 4),
                Text(AppStrings.appTagline,
                    style: AppTextStyles.bodySecondary),
              ],
            ),
          ),
          Row(
            children: [
              const ServerStatusBadge(),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => context.push(RouteNames.history),
                icon: const Icon(Icons.history_rounded,
                    color: AppColors.textSecondary),
              ),
              IconButton(
                onPressed: () => context.push(RouteNames.settings),
                icon: const Icon(Icons.settings_rounded,
                    color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
