import 'package:fittrack/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uygulama temasi Turkce karakterleri render eder', (
    tester,
  ) async {
    const characters = 'ç Ç ğ Ğ ı İ ö Ö ş Ş ü Ü';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: Text(characters)),
      ),
    );

    expect(find.text(characters), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
