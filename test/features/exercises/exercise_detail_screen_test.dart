import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_media.dart';
import 'package:fittrack/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:fittrack/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_detail_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'exercise detail tüm metadata ve instructions alanlarını gösterir',
    (tester) async {
      await _pumpDetail(tester, _Repository(result: const Success(_detail)));
      await tester.pumpAndSettle();

      expect(find.text('Lat Pulldown'), findsOneWidget);
      expect(find.text('Egzersiz Detayı'), findsOneWidget);
      expect(find.byKey(const Key('exercise-media-empty')), findsOneWidget);
      expect(
        find.text('Bu hareket için henüz görsel bulunmuyor.'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Barı üst göğse kontrollü biçimde çekin.'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Barı üst göğse kontrollü biçimde çekin.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('exercise-info-card')),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Sırt'), findsOneWidget);
      expect(find.text('Biceps • Ön Kol'), findsOneWidget);
      expect(find.text('Kablo'), findsOneWidget);
      expect(find.text('Kuvvet'), findsOneWidget);
      expect(find.text('Başlangıç'), findsOneWidget);
      expect(find.byKey(const Key('exercise-info-card')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('exercise-instructions-card')),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Nasıl Yapılır?'), findsOneWidget);
      expect(
        find.byKey(const Key('exercise-instructions-card')),
        findsOneWidget,
      );
      expect(find.text('Barı omuz genişliğinde tut.'), findsOneWidget);
      expect(
        find.byKey(const Key('exercise-instruction-number-1')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Barı kontrollü biçimde yukarı bırak.'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Barı kontrollü biçimde yukarı bırak.'), findsOneWidget);
    },
  );

  testWidgets('media fixture uygun media alanında render edilir', (
    tester,
  ) async {
    await _pumpDetail(
      tester,
      _Repository(result: const Success(_detailWithMedia)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise-media-list')), findsOneWidget);
    expect(find.byKey(const Key('exercise-media-video-id')), findsOneWidget);
    expect(
      find.byKey(const Key('exercise-media-page-indicator')),
      findsOneWidget,
    );
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Bu hareket için henüz görsel bulunmuyor.'), findsNothing);
  });

  testWidgets('GIF media network image olarak render edilir', (tester) async {
    await _pumpDetail(
      tester,
      _Repository(result: const Success(_detailWithGif)),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));
    expect(find.byKey(const Key('exercise-media-gif-id')), findsOneWidget);
    expect(image.fit, BoxFit.contain);
    expect(image.gaplessPlayback, isTrue);
  });

  testWidgets('geçersiz GIF URL placeholder gösterir', (tester) async {
    await _pumpDetail(
      tester,
      _Repository(result: const Success(_detailWithBrokenGif)),
    );
    await tester.pumpAndSettle();

    expect(find.text('GIF'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('detail yüklenirken loading state gösterilir', (tester) async {
    final completer = Completer<Result<ExerciseDetail?>>();
    await _pumpDetail(tester, _Repository(loader: (_) => completer.future));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(const Success(_detail));
    await tester.pumpAndSettle();
  });

  testWidgets('exercise bulunamadığında not-found state gösterilir', (
    tester,
  ) async {
    await _pumpDetail(tester, _Repository(result: const Success(null)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise-detail-not-found')), findsOneWidget);
    expect(find.text('Egzersiz bulunamadı.'), findsOneWidget);
  });

  testWidgets('detail error state retry ile yeniden yüklenir', (tester) async {
    var calls = 0;
    final repository = _Repository(
      loader: (_) async {
        calls++;
        return calls == 1
            ? const Failure(UnknownAppException('Test hatası'))
            : const Success(_detail);
      },
    );
    await _pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(find.text('Egzersiz detayı yüklenemedi.'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(find.text('Lat Pulldown'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('uzun ad ve nullable metadata güvenli empty değerleri gösterir', (
    tester,
  ) async {
    await _pumpDetail(
      tester,
      _Repository(result: const Success(_detailWithNullMetadata)),
    );
    await tester.pumpAndSettle();

    expect(find.text(_longExerciseName), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Biceps • Triceps • Ön Kol • Omuz • Karın'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Biceps • Triceps • Ön Kol • Omuz • Karın'),
      findsOneWidget,
    );
    expect(find.text('Belirtilmemiş'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bu hareket için henüz talimat eklenmemiş.'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Bu hareket için henüz talimat eklenmemiş.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpDetail(
  WidgetTester tester,
  ExerciseRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [exerciseRepositoryProvider.overrideWithValue(repository)],
      child: _app(const ExerciseDetailScreen(exerciseId: 'exercise-id')),
    ),
  );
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
  _Repository({
    this.result = const Success<ExerciseDetail?>(_detail),
    this.loader,
  });

  final Result<ExerciseDetail?> result;
  final Future<Result<ExerciseDetail?>> Function(String exerciseId)? loader;

  @override
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises() async =>
      const Success([]);

  @override
  Future<Result<ExerciseDetail?>> loadExerciseDetail(String exerciseId) {
    return loader?.call(exerciseId) ?? Future.value(result);
  }
}

const _detail = ExerciseDetail(
  id: 'exercise-id',
  name: 'Lat Pulldown',
  slug: 'lat-pulldown',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Biceps', 'Ön Kol'],
  equipment: 'Kablo',
  exerciseType: 'strength',
  description: 'Barı üst göğse kontrollü biçimde çekin.',
  difficulty: 'beginner',
  instructions: [
    'Barı omuz genişliğinde tut.',
    'Omuzlarını aşağı çekerek barı göğsüne indir.',
    'Barı kontrollü biçimde yukarı bırak.',
  ],
  isActive: true,
  media: [],
);

const _detailWithMedia = ExerciseDetail(
  id: 'exercise-id',
  name: 'Lat Pulldown',
  slug: 'lat-pulldown',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Biceps', 'Ön Kol'],
  equipment: 'Kablo',
  exerciseType: 'strength',
  description: 'Barı üst göğse kontrollü biçimde çekin.',
  difficulty: 'beginner',
  instructions: ['Hazırlan.', 'Barı çek.', 'Kontrollü dön.'],
  isActive: true,
  media: [
    ExerciseMedia(
      id: 'video-id',
      exerciseId: 'exercise-id',
      mediaType: 'video',
      storagePath: 'exercises/lat-pulldown.mp4',
      url: 'https://example.com/lat-pulldown.mp4',
      thumbnailPath: null,
      sortOrder: 0,
      isActive: true,
    ),
    ExerciseMedia(
      id: 'image-id',
      exerciseId: 'exercise-id',
      mediaType: 'image',
      storagePath: 'exercises/lat-pulldown.jpg',
      url: 'https://example.com/lat-pulldown.jpg',
      thumbnailPath: null,
      sortOrder: 1,
      isActive: true,
    ),
  ],
);

const _detailWithGif = ExerciseDetail(
  id: 'exercise-id',
  name: 'Lat Pulldown',
  slug: 'lat-pulldown',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Biceps'],
  equipment: 'Kablo',
  exerciseType: 'strength',
  description: 'Kontrollü çekin.',
  difficulty: 'beginner',
  instructions: ['Hazırlan.', 'Çek.', 'Kontrollü dön.'],
  isActive: true,
  media: [
    ExerciseMedia(
      id: 'gif-id',
      exerciseId: 'exercise-id',
      mediaType: 'gif',
      storagePath: 'exercises/lat-pulldown/exercise.gif',
      url: 'https://example.com/exercise.gif',
      thumbnailPath: null,
      sortOrder: 0,
      isActive: true,
    ),
  ],
);

const _detailWithBrokenGif = ExerciseDetail(
  id: 'exercise-id',
  name: 'Lat Pulldown',
  slug: 'lat-pulldown',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Biceps'],
  equipment: 'Kablo',
  exerciseType: 'strength',
  description: 'Kontrollü çekin.',
  difficulty: 'beginner',
  instructions: ['Hazırlan.', 'Çek.', 'Kontrollü dön.'],
  isActive: true,
  media: [
    ExerciseMedia(
      id: 'broken-gif-id',
      exerciseId: 'exercise-id',
      mediaType: 'gif',
      storagePath: 'exercises/lat-pulldown/exercise.gif',
      url: 'not-a-url',
      thumbnailPath: null,
      sortOrder: 0,
      isActive: true,
    ),
  ],
);

const _longExerciseName =
    'Tek Kol Destekli Kontrollü Kablo Çekiş Egzersizi Varyasyonu';

const _detailWithNullMetadata = ExerciseDetail(
  id: 'exercise-id',
  name: _longExerciseName,
  slug: 'long-exercise',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Biceps', 'Triceps', 'Ön Kol', 'Omuz', 'Karın'],
  equipment: 'Kablo',
  exerciseType: 'strength',
  description: 'Kontrollü hareket edin.',
  difficulty: null,
  instructions: null,
  isActive: true,
  media: [],
);
