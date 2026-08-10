import 'package:fittrack/app/app.dart';
import 'package:fittrack/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uygulama Turkce altyapi ekranini acar', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FitnessApp()));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AppShellScreen));
    final localizations = AppLocalizations.of(context);

    expect(find.text(localizations.foundationReady), findsOneWidget);
  });
}
