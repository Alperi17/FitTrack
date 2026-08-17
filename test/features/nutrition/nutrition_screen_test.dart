import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:fittrack/features/nutrition/presentation/screens/nutrition_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('arama alanı tüm Türkçe karakterleri görünür değerde korur', (
    tester,
  ) async {
    const input = 'ç Ç ğ Ğ ı İ ö Ö ş Ş ü Ü';
    await _pumpPicker(tester, foods: const [_yogurt]);

    await tester.enterText(find.byType(TextField), input);

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      input,
    );
  });

  testWidgets('77 besinlik katalog kaydırılarak görüntülenir', (tester) async {
    final foods = List.generate(
      77,
      (index) => _food(
        id: 'food-$index',
        name: 'Besin ${(index + 1).toString().padLeft(2, '0')}',
      ),
    );

    await _pumpPicker(tester, foods: foods);
    expect(find.text('Besin 01'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Besin 77'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Besin 77'), findsOneWidget);
  });

  testWidgets('besin satırı porsiyon, kalori ve birimli makroları gösterir', (
    tester,
  ) async {
    await _pumpPicker(
      tester,
      foods: const [
        FoodItem(
          id: 'chicken',
          name: 'Tavuk Göğsü, Pişmiş',
          source: 'public',
          servingQuantity: 100,
          servingUnit: 'g',
          calories: 165,
          proteinG: 31,
          carbohydrateG: 0,
          fatG: 3.6,
          isFavorite: false,
        ),
      ],
    );

    expect(find.text('Tavuk Göğsü, Pişmiş'), findsOneWidget);
    expect(find.text('100 g'), findsOneWidget);
    expect(find.text('165 kcal'), findsOneWidget);
    expect(find.text('P 31 g'), findsOneWidget);
    expect(find.text('K 0 g'), findsOneWidget);
    expect(find.text('Y 3.6 g'), findsOneWidget);
  });

  testWidgets('g, ml, adet ve dilim porsiyonlarını gösterir', (tester) async {
    await _pumpPicker(
      tester,
      foods: const [
        FoodItem(
          id: 'g',
          name: 'Gram Besin',
          source: 'public',
          servingQuantity: 100,
          servingUnit: 'g',
          calories: 10,
          proteinG: 1,
          carbohydrateG: 1,
          fatG: 1,
          isFavorite: false,
        ),
        FoodItem(
          id: 'ml',
          name: 'Mililitre Besin',
          source: 'public',
          servingQuantity: 100,
          servingUnit: 'ml',
          calories: 10,
          proteinG: 1,
          carbohydrateG: 1,
          fatG: 1,
          isFavorite: false,
        ),
        FoodItem(
          id: 'adet',
          name: 'Adet Besin',
          source: 'public',
          servingQuantity: 1,
          servingUnit: 'adet',
          calories: 10,
          proteinG: 1,
          carbohydrateG: 1,
          fatG: 1,
          isFavorite: false,
        ),
        FoodItem(
          id: 'dilim',
          name: 'Dilim Besin',
          source: 'public',
          servingQuantity: 1,
          servingUnit: 'dilim',
          calories: 10,
          proteinG: 1,
          carbohydrateG: 1,
          fatG: 1,
          isFavorite: false,
        ),
      ],
    );

    expect(find.text('100 g'), findsOneWidget);
    expect(find.text('100 ml'), findsOneWidget);
    expect(find.text('1 adet'), findsOneWidget);
    expect(find.text('1 dilim'), findsOneWidget);
  });

  testWidgets('Türkçe ve ASCII aramalar aynı gerçek isimleri bulur', (
    tester,
  ) async {
    const foods = [
      _yogurt,
      FoodItem(
        id: 'strawberry',
        name: 'Çilek',
        source: 'public',
        servingQuantity: 100,
        servingUnit: 'g',
        calories: 32,
        proteinG: 0.7,
        carbohydrateG: 7.7,
        fatG: 0.3,
        isFavorite: false,
      ),
      FoodItem(
        id: 'milk',
        name: 'Süt',
        source: 'public',
        servingQuantity: 100,
        servingUnit: 'ml',
        calories: 61,
        proteinG: 3.2,
        carbohydrateG: 4.8,
        fatG: 3.3,
        isFavorite: false,
      ),
      FoodItem(
        id: 'turkey',
        name: 'Hindi Göğsü',
        source: 'public',
        servingQuantity: 100,
        servingUnit: 'g',
        calories: 147,
        proteinG: 30.1,
        carbohydrateG: 0,
        fatG: 2.1,
        isFavorite: false,
      ),
      FoodItem(
        id: 'egg',
        name: 'Yumurta',
        source: 'public',
        servingQuantity: 1,
        servingUnit: 'adet',
        calories: 72,
        proteinG: 6.3,
        carbohydrateG: 0.4,
        fatG: 4.8,
        isFavorite: false,
      ),
      FoodItem(
        id: 'chicken',
        name: 'Tavuk Göğsü',
        source: 'public',
        servingQuantity: 100,
        servingUnit: 'g',
        calories: 165,
        proteinG: 31,
        carbohydrateG: 0,
        fatG: 3.6,
        isFavorite: false,
      ),
    ];
    await _pumpPicker(tester, foods: foods);

    for (final queryAndResult in const {
      'tavuk': 'Tavuk Göğsü',
      'yumurta': 'Yumurta',
      'yoğurt': 'Yoğurt, Sade',
      'YOĞURT': 'Yoğurt, Sade',
      'hindi': 'Hindi Göğsü',
      'çilek': 'Çilek',
      'ÇİLEK': 'Çilek',
      'süt': 'Süt',
      'SÜT': 'Süt',
      'yogurt': 'Yoğurt, Sade',
      'cilek': 'Çilek',
      'sut': 'Süt',
    }.entries) {
      await tester.enterText(find.byType(TextField), queryAndResult.key);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text(queryAndResult.value), findsOneWidget);
    }
  });

  testWidgets('arama filtresi 250 ms debounce sonrasında uygulanır', (
    tester,
  ) async {
    await _pumpPicker(tester, foods: const [_yogurt, _banana]);

    await tester.enterText(find.byType(TextField), 'yogurt');
    await tester.pump(const Duration(milliseconds: 249));
    expect(find.text('Muz'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Yoğurt, Sade'), findsOneWidget);
    expect(find.text('Muz'), findsNothing);
  });

  testWidgets('arama, favori ve gerçek katalog empty state ayrılır', (
    tester,
  ) async {
    await _pumpPicker(tester, foods: const [_yogurt]);
    await tester.enterText(find.byType(TextField), 'bulunmayan');
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Aradığın besin bulunamadı.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Favoriler'));
    await tester.pump();
    expect(find.text('Henüz favori besinin yok.'), findsOneWidget);

    await _pumpPicker(tester, foods: const []);
    expect(find.text('Henüz besin bulunmuyor.'), findsOneWidget);
  });

  testWidgets('loading placeholder ile gösterilir', (tester) async {
    final completer = Completer<FoodCatalog>();
    await _pumpPicker(tester, catalogFuture: completer.future, settle: false);
    await tester.pump();

    expect(find.byKey(const ValueKey('food-catalog-loading')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('error state retry ile kataloğu yeniden yükler', (tester) async {
    var loadCount = 0;
    await _pumpPicker(
      tester,
      catalogLoader: () async {
        loadCount++;
        if (loadCount == 1) throw StateError('network');
        return const FoodCatalog(foods: [_yogurt]);
      },
    );

    expect(find.text('Yiyecek kataloğu yüklenemedi.'), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Yoğurt, Sade'), findsOneWidget);
    expect(loadCount, 2);
  });

  testWidgets('favori ekleme, kaldırma ve filtreleme korunur', (tester) async {
    final repository = _FavoriteRepository(const [_yogurt, _banana]);
    await _pumpPicker(tester, repository: repository);

    await tester.tap(find.byTooltip('Favoriye ekle').first);
    await tester.pumpAndSettle();
    expect(repository.favoriteUpdates, [('yogurt', true)]);

    await tester.tap(find.text('Favoriler'));
    await tester.pumpAndSettle();
    expect(find.text('Yoğurt, Sade'), findsOneWidget);
    expect(find.text('Muz'), findsNothing);

    await tester.tap(find.byTooltip('Favoriden çıkar'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz favori besinin yok.'), findsOneWidget);
    expect(repository.favoriteUpdates.last, ('yogurt', false));
  });

  testWidgets('besin seçimi doğru porsiyon ekranını açar', (tester) async {
    await _pumpPicker(tester, foods: const [_yogurt]);

    await tester.tap(find.text('Yoğurt, Sade'));
    await tester.pumpAndSettle();

    expect(find.text('Porsiyon belirle'), findsOneWidget);
    expect(find.text('Yoğurt, Sade'), findsOneWidget);
    expect(find.text('Referans porsiyon: 100 g'), findsOneWidget);
    expect(find.text('61'), findsOneWidget);
  });

  testWidgets('porsiyon alanı sayısal input kısıtını korur', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: FoodAmountScreen(mealType: _meal, date: _date, food: _yogurt),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '12aç,5');

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '12,5',
    );
  });

  testWidgets('uzun Türkçe besin adı overflow oluşturmaz', (tester) async {
    await _pumpPicker(
      tester,
      surfaceSize: const Size(320, 640),
      foods: [
        _food(
          id: 'long',
          name:
              'Çok Uzun Türkçe İsimli Tam Tahıllı Yoğurtlu ve Çilekli Besin Karışımı',
        ),
      ],
    );

    expect(tester.takeException(), isNull);
    expect(
      find.text(
        'Çok Uzun Türkçe İsimli Tam Tahıllı Yoğurtlu ve Çilekli Besin Karışımı',
      ),
      findsOneWidget,
    );
  });
}

Future<void> _pumpPicker(
  WidgetTester tester, {
  List<FoodItem>? foods,
  Future<FoodCatalog>? catalogFuture,
  Future<FoodCatalog> Function()? catalogLoader,
  NutritionRepository? repository,
  bool settle = true,
  Size surfaceSize = const Size(800, 900),
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final app = MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: FoodPickerScreen(mealType: _meal, date: _date),
  );
  final scope = repository != null
      ? ProviderScope(
          key: UniqueKey(),
          overrides: [
            nutritionRepositoryProvider.overrideWithValue(repository),
          ],
          child: app,
        )
      : ProviderScope(
          key: UniqueKey(),
          overrides: [
            foodCatalogProvider.overrideWith((ref) {
              if (catalogLoader != null) return catalogLoader();
              if (catalogFuture != null) return catalogFuture;
              return Future.value(FoodCatalog(foods: foods ?? const []));
            }),
          ],
          child: app,
        );

  await tester.pumpWidget(scope);
  if (settle) await tester.pumpAndSettle();
}

final _date = DateTime(2026, 8, 14);
const _meal = MealType(id: 'breakfast', name: 'Kahvaltı', sortOrder: 1);

const _yogurt = FoodItem(
  id: 'yogurt',
  name: 'Yoğurt, Sade',
  source: 'public',
  servingQuantity: 100,
  servingUnit: 'g',
  calories: 61,
  proteinG: 3.5,
  carbohydrateG: 4.7,
  fatG: 3.3,
  isFavorite: false,
);

const _banana = FoodItem(
  id: 'banana',
  name: 'Muz',
  source: 'public',
  servingQuantity: 100,
  servingUnit: 'g',
  calories: 89,
  proteinG: 1.1,
  carbohydrateG: 22.8,
  fatG: 0.3,
  isFavorite: false,
);

FoodItem _food({required String id, required String name}) {
  return FoodItem(
    id: id,
    name: name,
    source: 'public',
    servingQuantity: 100,
    servingUnit: 'g',
    calories: 100,
    proteinG: 10,
    carbohydrateG: 12,
    fatG: 4,
    isFavorite: false,
  );
}

class _FavoriteRepository implements NutritionRepository {
  _FavoriteRepository(List<FoodItem> foods) : _foods = List.of(foods);

  List<FoodItem> _foods;
  final favoriteUpdates = <(String, bool)>[];

  @override
  Future<Result<FoodCatalog>> loadCatalog() async =>
      Success(FoodCatalog(foods: _foods));

  @override
  Future<Result<void>> setFavorite(String foodId, bool isFavorite) async {
    favoriteUpdates.add((foodId, isFavorite));
    _foods = _foods
        .map(
          (food) => FoodItem(
            id: food.id,
            name: food.name,
            brand: food.brand,
            source: food.source,
            servingQuantity: food.servingQuantity,
            servingUnit: food.servingUnit,
            calories: food.calories,
            proteinG: food.proteinG,
            carbohydrateG: food.carbohydrateG,
            fatG: food.fatG,
            isFavorite: food.id == foodId ? isFavorite : food.isFavorite,
          ),
        )
        .toList(growable: false);
    return const Success(null);
  }

  @override
  Future<Result<void>> addFoodEntry(AddFoodEntryInput input) {
    throw UnimplementedError();
  }

  @override
  Future<Result<FoodItem>> createCustomFood(CustomFoodInput input) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> deleteFoodEntry(String entryId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<NutritionDay>> loadDay(DateTime date) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> repeatFoodEntry(RepeatFoodEntryInput input) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> updateFoodEntry(UpdateFoodEntryInput input) {
    throw UnimplementedError();
  }
}
