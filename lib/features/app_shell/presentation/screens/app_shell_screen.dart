import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.appName)),
      body: Center(
        child: Semantics(
          header: true,
          child: Text(
            localizations.foundationReady,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    );
  }
}
