import 'package:fittrack/core/config/app_environment.dart';
import 'package:fittrack/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:fittrack/features/auth/presentation/screens/auth_gate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const root = '/';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final isSupabaseConfigured = ref.watch(
    appEnvironmentProvider.select(
      (environment) => environment.isSupabaseConfigured,
    ),
  );
  final router = GoRouter(
    initialLocation: AppRoutes.root,
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) =>
            isSupabaseConfigured ? const AuthGate() : const AppShellScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
