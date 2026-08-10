import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) => user == null
          ? const AuthScreen()
          : AppShellScreen(
              userEmail: user.email,
              onSignOut: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
            ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        body: AppErrorView(onRetry: () => ref.invalidate(authStateProvider)),
      ),
    );
  }
}
