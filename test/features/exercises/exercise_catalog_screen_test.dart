import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
import 'package:fittrack/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:fittrack/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_catalog_screen.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_detail_screen.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_picker_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('arama alanı tüm Türkçe karakterleri görünür değerde korur', (
    tester,
  ) async {
    const input = 'ç Ç ğ Ğ ı İ ö Ö ş Ş ü Ü';
    await _pumpCatalog(tester, const Success([_bench, _row, _pushUp]));

    await tester.enterText(find.byType(TextField), input);

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      input,
    );
  });

  testWidgets('Türkçe ve ASCII egzersiz aramaları aynı kaydı bulur', (
    tester,
  ) async {
    await _pumpCatalog(tester, const Success([_bench, _row, _pushUp]));

    for (final query in const ['şınav', 'sinav', 'ŞINAV']) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Şınav'), findsOneWidget);
      expect(find.text('1 egzersiz bulundu'), findsOneWidget);
    }

    await tester.enterText(find.byType(TextField), 'row');
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Barbell Row'), findsOneWidget);
  });

  testWidgets('katalog listeyi, aramayı ve empty state durumunu gösterir', (
    tester,
  ) async {
    await _pumpCatalog(tester, const Success([_bench, _row]));

    expect(find.text('2 egzersiz bulundu'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Göğüs · Dumbbell'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'göğüs');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1 egzersiz bulundu'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Barbell Row'), findsNothing);

    await tester.enterText(find.byType(TextField), 'bulunmayan');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Egzersiz bulunamadı'), findsOneWidget);
  });

  testWidgets('arama temizleme UI ve filtre sonucunu anında sıfırlar', (
    tester,
  ) async {
    await _pumpCatalog(tester, const Success([_bench, _row]));

    await tester.enterText(find.byType(TextField), 'row');
    await tester.pump();
    expect(find.byTooltip('Aramayı temizle'), findsOneWidget);
    expect(find.text('2 egzersiz bulundu'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 egzersiz bulundu'), findsOneWidget);

    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pump();
    expect(find.byTooltip('Aramayı temizle'), findsNothing);
    expect(find.text('2 egzersiz bulundu'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '',
    );
  });

  testWidgets('egzersiz kartından detay ekranını açar', (tester) async {
    await _pumpCatalog(
      tester,
      const Success([_bench]),
      detailResult: const Success(_benchDetail),
    );

    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('exercise-info-card')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ana kas grubu'), findsOneWidget);
    expect(find.text('İkincil kas grupları'), findsOneWidget);
    expect(find.text('Kuvvet'), findsOneWidget);
    expect(find.text('Orta'), findsOneWidget);
  });

  testWidgets('detailden dönünce catalog arama ve filtre state korunur', (
    tester,
  ) async {
    await _pumpCatalog(
      tester,
      const Success([_bench, _row]),
      detailResult: const Success(_benchDetail),
    );

    await tester.enterText(find.byType(TextField), 'bench');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Ekipman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dumbbell').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('1 egzersiz bulundu'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'bench',
    );
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Dumbbell'))
          .selected,
      isTrue,
    );
  });

  testWidgets('kas grubu ve ekipman filtrelerini birlikte uygular', (
    tester,
  ) async {
    await _pumpCatalog(tester, const Success([_bench, _row]));

    await tester.tap(find.text('Kas grubu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Göğüs').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekipman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dumbbell').last);
    await tester.pumpAndSettle();

    expect(find.text('1 egzersiz bulundu'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Barbell Row'), findsNothing);
    expect(find.text('Temizle'), findsOneWidget);
  });

  testWidgets('picker seçilen egzersizi Navigator sonucu olarak döndürür', (
    tester,
  ) async {
    ExerciseCatalogItem? selected;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          exerciseRepositoryProvider.overrideWithValue(
            _Repository(const Success([_bench])),
          ),
        ],
        child: _app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    selected = await ExercisePickerScreen.show(context);
                  },
                  child: const Text('Picker aç'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Picker aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();

    expect(selected?.id, 'bench');
  });

  testWidgets('repository hatasında retry içeren error state gösterir', (
    tester,
  ) async {
    await _pumpCatalog(
      tester,
      const Failure(UnknownAppException('Test hatası')),
    );

    expect(find.text('Egzersiz kataloğu yüklenemedi.'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}

Future<void> _pumpCatalog(
  WidgetTester tester,
  Result<List<ExerciseCatalogItem>> result, {
  Result<ExerciseDetail?> detailResult = const Success(null),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exerciseRepositoryProvider.overrideWithValue(
          _Repository(result, detailResult: detailResult),
        ),
      ],
      child: _app(const ExerciseCatalogScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

MaterialApp _app(Widget home) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

class _Repository implements ExerciseRepository {
  const _Repository(this.result, {this.detailResult = const Success(null)});

  final Result<List<ExerciseCatalogItem>> result;
  final Result<ExerciseDetail?> detailResult;

  @override
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises() async =>
      result;

  @override
  Future<Result<ExerciseDetail?>> loadExerciseDetail(String exerciseId) async =>
      detailResult;
}

const _bench = ExerciseCatalogItem(
  id: 'bench',
  name: 'Bench Press',
  slug: 'bench-press',
  primaryMuscleGroup: 'Göğüs',
  secondaryMuscleGroups: ['Omuz', 'Arka Kol'],
  equipment: 'Dumbbell',
  exerciseType: 'strength',
  description: 'Dumbbellları kontrollü biçimde yukarı itin.',
);

const _row = ExerciseCatalogItem(
  id: 'row',
  name: 'Barbell Row',
  slug: 'barbell-row',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Ön Kol', 'Arka Omuz'],
  equipment: 'Barbell',
  exerciseType: 'strength',
  description: 'Barı gövdeye çekin.',
);

const _pushUp = ExerciseCatalogItem(
  id: 'push-up',
  name: 'Şınav',
  slug: 'push-up',
  primaryMuscleGroup: 'Göğüs',
  secondaryMuscleGroups: ['Triceps', 'Omuz'],
  equipment: 'Vücut Ağırlığı',
  exerciseType: 'strength',
  description: 'Gövdeyi düz tutarak kontrollü biçimde alçalıp yükselin.',
);

const _benchDetail = ExerciseDetail(
  id: 'bench',
  name: 'Bench Press',
  slug: 'bench-press',
  primaryMuscleGroup: 'Göğüs',
  secondaryMuscleGroups: ['Omuz', 'Triceps'],
  equipment: 'Dumbbell',
  exerciseType: 'strength',
  description: 'Dumbbellları kontrollü biçimde yukarı itin.',
  difficulty: 'intermediate',
  instructions: ['Hazırlan.', 'Ağırlığı it.', 'Kontrollü biçimde indir.'],
  isActive: true,
  media: [],
);
