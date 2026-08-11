import 'package:fittrack/app/app.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('eksik Supabase ayarinda hata ekrani acar', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FitnessApp()));
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorView), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });
}
