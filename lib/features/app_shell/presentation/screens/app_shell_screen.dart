import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:fittrack/features/programs/presentation/screens/program_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key, this.userEmail, this.onSignOut});

  final String? userEmail;
  final VoidCallback? onSignOut;

  @override
  ConsumerState<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends ConsumerState<AppShellScreen> {
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider).value;
    final authForm = ref.watch(authControllerProvider);
    final pages = [
      const DashboardScreen(),
      const ProgramScreen(),
      const _ComingSoonView(
        icon: Icons.restaurant_menu,
        title: 'Beslenme',
        message: 'Ogunlerini ve gunluk makrolarini buradan yoneteceksin.',
      ),
      const _ComingSoonView(
        icon: Icons.insights_outlined,
        title: 'Ilerleme',
        message: 'Olcumlerin ve performans gelisimin burada gorunecek.',
      ),
      _ProfileView(
        email: widget.userEmail ?? auth?.email,
        isLoading: authForm.isLoading,
        errorMessage: authForm.error?.message,
        onSignOut:
            widget.onSignOut ??
            () => ref.read(authControllerProvider.notifier).signOut(),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Antrenman',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: 'Beslenme',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Ilerleme',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _ComingSoonView extends StatelessWidget {
  const _ComingSoonView({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 52,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({
    required this.email,
    required this.isLoading,
    required this.errorMessage,
    required this.onSignOut,
  });

  final String? email;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Profil',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 28),
        CircleAvatar(
          radius: 34,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.person, size: 36),
        ),
        const SizedBox(height: 14),
        Text(
          email ?? 'FitTrack kullanicisi',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 32),
        if (errorMessage != null) ...[
          Text(
            errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: isLoading ? null : onSignOut,
          icon: isLoading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.logout),
          label: const Text('Cikis yap'),
        ),
      ],
    );
  }
}
