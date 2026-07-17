import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';
import '../../../data/local/preferences/app_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    debugPrint('[Splash] Starting navigation check...');
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    try {
      debugPrint('[Splash] Initializing preferences...');
      final prefs = AppPreferences();
      final hasSeenOnboarding = await prefs.hasSeenOnboarding();
      if (!mounted) return;
      
      debugPrint('[Splash] hasSeenOnboarding: $hasSeenOnboarding');

      if (hasSeenOnboarding) {
        debugPrint('[Splash] Navigating to Home');
        context.go(RouteNames.home);
      } else {
        debugPrint('[Splash] Navigating to Onboarding');
        context.go(RouteNames.onboarding);
      }
    } catch (e) {
      debugPrint('[Splash] Error during navigation: $e');
      if (!mounted) return;
      // Fallback: navigate to home if anything fails
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo icon
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.secondary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.4),
                      blurRadius: 32,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.translate_rounded,
                  size: 44,
                  color: Colors.white,
                ),
              )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 400.ms),

              const SizedBox(height: 24),

              Text(AppStrings.appName, style: AppTextStyles.display)
                  .animate()
                  .slideY(
                      begin: 0.3,
                      duration: 600.ms,
                      delay: 200.ms,
                      curve: Curves.easeOut)
                  .fadeIn(duration: 500.ms, delay: 200.ms),

              const SizedBox(height: 8),

              Text(
                AppStrings.appSubtitle,
                style: AppTextStyles.bodySecondary,
              ).animate().fadeIn(duration: 500.ms, delay: 500.ms),

              const SizedBox(height: 48),

              // Loading dots
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent,
                    ),
                  )
                      .animate(onPlay: (ctrl) => ctrl.repeat())
                      .scaleXY(
                        begin: 0.6,
                        end: 1.0,
                        duration: 600.ms,
                        delay: Duration(milliseconds: 150 * i),
                        curve: Curves.easeInOut,
                      )
                      .then()
                      .scaleXY(
                        begin: 1.0,
                        end: 0.6,
                        duration: 600.ms,
                        curve: Curves.easeInOut,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
