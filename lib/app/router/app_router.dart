import 'package:fittrack/app/router/app_flow_provider.dart';
import 'package:fittrack/app/router/router_refresh_notifier.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/auth/presentation/screens/auth_screen.dart';
import 'package:fittrack/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:fittrack/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:fittrack/features/workouts/presentation/screens/workout_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const auth = '/auth';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const workoutPattern = '/home/workout/:sessionId';

  static String workout(String sessionId) => '/home/workout/$sessionId';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier();
  ref.listen(appFlowProvider, (previous, next) => refreshNotifier.refresh());
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final flow = ref.read(appFlowProvider);
      final target = switch (flow.destination) {
        AppDestination.loading => AppRoutes.splash,
        AppDestination.authentication => AppRoutes.auth,
        AppDestination.passwordRecovery => AppRoutes.auth,
        AppDestination.onboarding => AppRoutes.onboarding,
        AppDestination.home => AppRoutes.home,
        AppDestination.error => AppRoutes.splash,
      };
      final isAllowedHomeLocation =
          flow.destination == AppDestination.home &&
          state.matchedLocation.startsWith(AppRoutes.home);
      return state.matchedLocation == target || isAllowedHomeLocation
          ? null
          : target;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const _AppFlowScreen(),
      ),
      GoRoute(
        path: AppRoutes.auth,
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const AppShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.workoutPattern,
        builder: (context, state) =>
            WorkoutScreen(sessionId: state.pathParameters['sessionId']!),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _AppFlowScreen extends ConsumerWidget {
  const _AppFlowScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(appFlowProvider);
    if (flow.destination == AppDestination.error) {
      return Scaffold(
        body: AppErrorView(
          onRetry: () {
            ref.invalidate(authStateProvider);
            ref.invalidate(onboardingCompletedProvider);
          },
        ),
      );
    }
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
