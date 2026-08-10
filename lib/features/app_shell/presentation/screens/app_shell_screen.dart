import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key, this.userEmail, this.onSignOut});

  final String? userEmail;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.appName),
        actions: [
          if (onSignOut != null)
            IconButton(
              tooltip: localizations.signOut,
              onPressed: onSignOut,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: Center(
        child: Semantics(
          header: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizations.foundationReady,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (userEmail != null) ...[
                const SizedBox(height: 8),
                Text(userEmail!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
