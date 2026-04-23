import 'package:go_router/go_router.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/scanner/presentation/analysis_result_screen.dart';
import '../../features/greenhouse_map/presentation/greenhouse_map_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/scanner',
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: '/result',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>;
          return AnalysisResultScreen(
            imagePath: extras['imagePath'],
            apiResponse: extras['apiResponse'],
          );
        },
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => const GreenhouseMapScreen(),
      ),
    ],
  );
}
