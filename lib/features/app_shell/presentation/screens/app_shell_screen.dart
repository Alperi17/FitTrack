import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:fittrack/features/nutrition/presentation/screens/nutrition_screen.dart';
import 'package:fittrack/features/profile/presentation/screens/profile_screen.dart';
import 'package:fittrack/features/programs/presentation/screens/program_screen.dart';
import 'package:fittrack/features/progress/presentation/screens/progress_screen.dart';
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
    final pages = [
      const DashboardScreen(),
      const ProgramScreen(),
      const NutritionScreen(),
      const ProgressScreen(),
      ProfileScreen(
        fallbackEmail: widget.userEmail ?? auth?.email,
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
            label: 'İlerleme',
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
