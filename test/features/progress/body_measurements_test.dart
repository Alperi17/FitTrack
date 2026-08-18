import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fittrack/features/progress/presentation/widgets/body_measurements_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BodyMeasurementType', () {
    test('whitelist degerleri ve Turkce etiketleri merkezidir', () {
      expect(BodyMeasurementType.values.map((type) => type.databaseValue), [
        'waist',
        'chest',
        'arm',
        'hip',
        'leg',
      ]);
      expect(BodyMeasurementType.values.map((type) => type.label), [
        'Bel',
        'Göğüs',
        'Kol',
        'Kalça',
        'Bacak',
      ]);
    });
  });

  group('body measurement validation', () {
    test('DB numeric(8,2) ve pozitif deger sinirlarini uygular', () {
      expect(validateBodyMeasurementValue('82,25'), isNull);
      expect(validateBodyMeasurementValue('0'), isNotNull);
      expect(validateBodyMeasurementValue('-1'), isNotNull);
      expect(validateBodyMeasurementValue('12.345'), isNotNull);
      expect(validateBodyMeasurementValue('1000000'), isNotNull);
      expect(validateBodyMeasurementValue('abc'), isNotNull);
    });
  });

  testWidgets('bos olcum durumu gosterilir', (tester) async {
    await _pumpSection(tester, _BodyRepository.empty());
    await tester.pumpAndSettle();

    expect(find.text('Vücut ölçümleri'), findsOneWidget);
    expect(find.text('Bu aralıkta ölçüm kaydı yok.'), findsOneWidget);
  });

  testWidgets('tek olcum son degeri ve yetersiz degisimi gosterir', (
    tester,
  ) async {
    await _pumpSection(
      tester,
      _BodyRepository.data([_measurement('one', 84, DateTime(2026, 8, 10))]),
    );
    await tester.pumpAndSettle();

    expect(find.text('84.0 cm'), findsWidgets);
    expect(find.text('Yeterli veri yok'), findsOneWidget);
    expect(
      find.text('Değişimi görmek için ikinci bir ölçüm ekle.'),
      findsOneWidget,
    );
  });

  testWidgets('coklu olcum son degeri ve 7 gunluk degisimi gosterir', (
    tester,
  ) async {
    await _pumpSection(
      tester,
      _BodyRepository.data([
        _measurement('one', 85, DateTime(2026, 8, 5)),
        _measurement('two', 82.5, DateTime(2026, 8, 11)),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Son ölçüm'), findsOneWidget);
    expect(find.text('7 günlük değişim'), findsOneWidget);
    expect(find.text('-2.5 cm'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('loading ve error durumlari gosterilir', (tester) async {
    final completer = Completer<Result<BodyMeasurementSeries>>();
    await _pumpSection(tester, _BodyRepository.pending(completer));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await _pumpSection(tester, _BodyRepository.error());
    await tester.pumpAndSettle();
    expect(find.text('Vücut ölçümleri yüklenemedi.'), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);
  });

  testWidgets('form validation ve basarili kayit calisir', (tester) async {
    final repository = _BodyRepository.empty();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [progressRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AddBodyMeasurementSheet(initialType: BodyMeasurementType.leg),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('save-body-measurement')));
    await tester.pump();
    expect(find.text('Geçerli bir ölçüm gir.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('body-measurement-value')),
      '61,25',
    );
    await tester.tap(find.byKey(const Key('save-body-measurement')));
    await tester.pumpAndSettle();

    expect(repository.lastInput?.type, BodyMeasurementType.leg);
    expect(repository.lastInput?.valueCm, 61.25);
  });
}

BodyMeasurement _measurement(String id, double value, DateTime date) {
  return BodyMeasurement(
    id: id,
    type: BodyMeasurementType.waist,
    valueCm: value,
    measuredAt: date,
  );
}

Future<void> _pumpSection(WidgetTester tester, ProgressRepository repository) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [progressRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: BodyMeasurementsSection(),
          ),
        ),
      ),
    ),
  );
}

class _BodyRepository implements ProgressRepository {
  _BodyRepository._(this._load);

  factory _BodyRepository.empty() => _BodyRepository.data(const []);

  factory _BodyRepository.data(List<BodyMeasurement> measurements) {
    return _BodyRepository._(
      (type, range) async => Success(
        BodyMeasurementSeries(
          type: type,
          range: range,
          measurements: measurements,
        ),
      ),
    );
  }

  factory _BodyRepository.error() => _BodyRepository._(
    (type, range) async =>
        const Failure(UnknownAppException('Ölçümler yüklenemedi.')),
  );

  factory _BodyRepository.pending(
    Completer<Result<BodyMeasurementSeries>> completer,
  ) => _BodyRepository._((type, range) => completer.future);

  final Future<Result<BodyMeasurementSeries>> Function(
    BodyMeasurementType type,
    ProgressRange range,
  )
  _load;
  AddBodyMeasurementInput? lastInput;

  @override
  Future<Result<void>> addBodyMeasurement(AddBodyMeasurementInput input) async {
    lastInput = input;
    return const Success(null);
  }

  @override
  Future<Result<void>> addWeight(AddWeightInput input) async =>
      const Success(null);

  @override
  Future<Result<BodyMeasurementSeries>> loadBodyMeasurements(
    BodyMeasurementType type,
    ProgressRange range,
  ) => _load(type, range);

  @override
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range) =>
      throw UnimplementedError();
}
