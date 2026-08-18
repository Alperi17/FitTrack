import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NutritionActionController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> addFoodEntry(AddFoodEntryInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(nutritionRepositoryProvider)
        .addFoodEntry(input);
    return switch (result) {
      Success<void>() => _entryAdded(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  Future<bool> setFavorite(String foodId, bool isFavorite) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(nutritionRepositoryProvider)
        .setFavorite(foodId, isFavorite);
    return switch (result) {
      Success<void>() => _favoriteUpdated(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  Future<bool> updateFoodEntry(UpdateFoodEntryInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(nutritionRepositoryProvider)
        .updateFoodEntry(input);
    return switch (result) {
      Success<void>() => _nutritionChanged(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  Future<bool> deleteFoodEntry(String entryId) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(nutritionRepositoryProvider)
        .deleteFoodEntry(entryId);
    return switch (result) {
      Success<void>() => _nutritionChanged(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  Future<bool> repeatFoodEntry(RepeatFoodEntryInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(nutritionRepositoryProvider)
        .repeatFoodEntry(input);
    return switch (result) {
      Success<void>() => _nutritionChanged(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  Future<FoodItem?> createCustomFood(CustomFoodInput input) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    final result = await ref
        .read(nutritionRepositoryProvider)
        .createCustomFood(input);
    return switch (result) {
      Success<FoodItem>(:final data) => _customFoodCreated(data),
      Failure<FoodItem>(:final error) => _failFood(error),
    };
  }

  bool _entryAdded() {
    return _nutritionChanged();
  }

  bool _nutritionChanged() {
    state = const AsyncData(null);
    ref.invalidate(nutritionDayProvider);
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(progressSummaryProvider);
    ref.invalidate(gamificationSummaryProvider);
    return true;
  }

  FoodItem _customFoodCreated(FoodItem food) {
    state = const AsyncData(null);
    ref.invalidate(foodCatalogProvider);
    return food;
  }

  bool _favoriteUpdated() {
    state = const AsyncData(null);
    ref.invalidate(foodCatalogProvider);
    return true;
  }

  bool _fail(Object error) {
    state = AsyncError(error, StackTrace.current);
    return false;
  }

  FoodItem? _failFood(Object error) {
    state = AsyncError(error, StackTrace.current);
    return null;
  }
}

final nutritionActionControllerProvider =
    AsyncNotifierProvider<NutritionActionController, void>(
      NutritionActionController.new,
    );
