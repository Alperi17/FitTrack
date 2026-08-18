import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/programs/presentation/screens/program_detail_screen.dart';
import 'package:fittrack/features/programs/presentation/widgets/program_catalog_content.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('program listesini ve 3/4/5/6 gün filtrelerini gösterir', (
    tester,
  ) async {
    await _pumpCatalog(tester);

    expect(find.text('5 program bulundu'), findsOneWidget);
    for (final days in [3, 4, 5, 6]) {
      expect(find.text('$days Gün'), findsOneWidget);
    }

    await tester.tap(find.text('5 Gün'));
    await tester.pumpAndSettle();
    expect(find.text('2 program bulundu'), findsOneWidget);
    expect(find.text('PPL + Upper Lower'), findsOneWidget);
    expect(find.text('Bölgesel Hipertrofi'), findsOneWidget);
    expect(find.text('Upper Lower Başlangıç'), findsNothing);
  });

  testWidgets('arama, split filtresi ve empty state birlikte çalışır', (
    tester,
  ) async {
    await _pumpCatalog(tester);

    await tester.enterText(find.byType(TextField), 'BOLGESEL');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Bölgesel Hipertrofi'), findsOneWidget);
    expect(find.text('1 program bulundu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bulunmayan');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Program bulunamadı'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Program türü'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upper / Lower').last);
    await tester.pumpAndSettle();
    expect(find.text('Upper Lower Başlangıç'), findsOneWidget);
    expect(find.text('Push Pull Legs Çift Döngü'), findsNothing);
  });

  testWidgets('arama temizleme UI ve filtre sonucunu anında sıfırlar', (
    tester,
  ) async {
    await _pumpCatalog(tester);

    await tester.enterText(find.byType(TextField), 'bölgesel');
    await tester.pump();
    expect(find.byTooltip('Aramayı temizle'), findsOneWidget);
    expect(find.text('5 program bulundu'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 program bulundu'), findsOneWidget);

    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pump();
    expect(find.byTooltip('Aramayı temizle'), findsNothing);
    expect(find.text('5 program bulundu'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '',
    );
  });

  testWidgets(
    'kart seçimini ve program detayındaki split ile egzersizi gösterir',
    (tester) async {
      await _pumpCatalog(tester, openDetail: true);

      await tester.tap(find.text('Upper Lower Başlangıç'));
      await tester.pumpAndSettle();
      expect(find.byType(ProgramDetailScreen), findsOneWidget);
      expect(find.text('Upper / Lower'), findsOneWidget);
      expect(find.text('Gün 1 - Upper'), findsOneWidget);

      await tester.tap(find.text('Gün 1 - Upper'));
      await tester.pumpAndSettle();
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.textContaining('3 x 8-10'), findsOneWidget);
    },
  );
}

Future<void> _pumpCatalog(
  WidgetTester tester, {
  bool openDetail = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programRepositoryProvider.overrideWithValue(
          const _Repository(Success(_programs)),
        ),
      ],
      child: _app(
        openDetail
            ? const _CatalogNavigator()
            : ProgramCatalogContent(onProgramTap: (_) {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _CatalogNavigator extends StatelessWidget {
  const _CatalogNavigator();

  @override
  Widget build(BuildContext context) {
    return ProgramCatalogContent(
      onProgramTap: (program) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ProgramDetailScreen(templateId: program.id),
        ),
      ),
    );
  }
}

MaterialApp _app(Widget home) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );
}

class _Repository implements ProgramRepository {
  const _Repository(this.catalog);

  final Result<List<TrainingProgram>> catalog;

  @override
  Future<Result<void>> addExercise(String dayId, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateExercise(String id, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> deleteExercise(String id) => throw UnimplementedError();

  @override
  Future<Result<String>> joinProgram(String templateId) async =>
      const Success('user-program');

  @override
  Future<Result<TrainingProgram?>> loadActiveProgram() async =>
      const Success(null);

  @override
  Future<Result<List<TrainingProgram>>> loadCatalog() async => catalog;

  @override
  Future<Result<TrainingProgram>> loadTemplate(String templateId) async =>
      Success(_programs.firstWhere((program) => program.id == templateId));
}

const _programs = [
  TrainingProgram(
    id: 'full-body',
    title: 'Başlangıç Full Body',
    description: 'Üç günlük tüm vücut programı',
    goal: 'general_fitness',
    level: 'beginner',
    daysPerWeek: 3,
    splitType: 'full_body',
    equipment: ['Dumbbell'],
    days: [],
  ),
  TrainingProgram(
    id: 'upper-lower',
    title: 'Upper Lower Başlangıç',
    description: 'Dört günlük üst ve alt vücut programı',
    goal: 'general_fitness',
    level: 'beginner',
    daysPerWeek: 4,
    splitType: 'upper_lower',
    equipment: ['Barbell'],
    days: [
      ProgramDay(
        id: 'day-1',
        dayNumber: 1,
        title: 'Gün 1 - Upper',
        description: 'Üst vücut',
        exercises: [
          ProgramExercise(
            id: 'relation',
            exerciseId: 'bench',
            name: 'Bench Press',
            primaryMuscleGroup: 'Göğüs',
            equipment: 'Barbell',
            exerciseType: 'strength',
            sortOrder: 1,
            targetSets: 3,
            targetRepsMin: 8,
            targetRepsMax: 10,
            restSeconds: 90,
          ),
        ],
      ),
    ],
  ),
  TrainingProgram(
    id: 'hybrid',
    title: 'PPL + Upper Lower',
    description: 'Beş günlük hibrit program',
    goal: 'muscle_gain',
    level: 'intermediate',
    daysPerWeek: 5,
    splitType: 'hybrid',
    equipment: ['Barbell'],
    days: [],
  ),
  TrainingProgram(
    id: 'ppl',
    title: 'Push Pull Legs Çift Döngü',
    description: 'Altı günlük ileri program',
    goal: 'muscle_gain',
    level: 'advanced',
    daysPerWeek: 6,
    splitType: 'push_pull_legs',
    equipment: ['Barbell'],
    days: [],
  ),
  TrainingProgram(
    id: 'body-part',
    title: 'Bölgesel Hipertrofi',
    description: 'Beş günlük bölgesel program',
    goal: 'muscle_gain',
    level: 'advanced',
    daysPerWeek: 5,
    splitType: 'body_part',
    equipment: ['Makine'],
    days: [],
  ),
];
