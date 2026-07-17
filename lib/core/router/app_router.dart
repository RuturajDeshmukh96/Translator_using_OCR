import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/upload/image_upload_screen.dart';
import '../../presentation/screens/upload/pdf_upload_screen.dart';
import '../../presentation/screens/upload/camera_capture_screen.dart';
import '../../presentation/screens/processing/processing_screen.dart';
import '../../presentation/screens/result/result_screen.dart';
import '../../presentation/screens/history/history_screen.dart';
import '../../presentation/screens/history_detail/history_detail_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/about/about_screen.dart';
import '../../presentation/screens/error/error_screen.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.home,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (ctx, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (ctx, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.home,
        builder: (ctx, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RouteNames.imageUpload,
        builder: (ctx, state) => const ImageUploadScreen(),
      ),
      GoRoute(
        path: RouteNames.pdfUpload,
        builder: (ctx, state) => const PdfUploadScreen(),
      ),
      GoRoute(
        path: RouteNames.camera,
        builder: (ctx, state) => const CameraCaptureScreen(),
      ),
      GoRoute(
        path: RouteNames.processing,
        builder: (ctx, state) => const ProcessingScreen(),
      ),
      GoRoute(
        path: RouteNames.result,
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return ResultScreen(resultData: extra);
        },
      ),
      GoRoute(
        path: RouteNames.history,
        builder: (ctx, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '${RouteNames.historyDetail}/:id',
        builder: (ctx, state) => HistoryDetailScreen(
          historyId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (ctx, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.about,
        builder: (ctx, state) => const AboutScreen(),
      ),
      GoRoute(
        path: RouteNames.error,
        builder: (ctx, state) => const ErrorScreen(),
      ),
    ],
  );
});
