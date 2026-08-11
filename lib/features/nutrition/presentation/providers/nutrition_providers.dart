import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/nutrition/data/repositories/supabase_nutrition_repository.dart';
import 'package:fittrack/features/nutrition/data/services/nutrition_service.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final nutritionServiceProvider = Provider<NutritionDataSource>((ref) {
  return NutritionService(ref.watch(supabaseClientProvider));
});

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return SupabaseNutritionRepository(ref.watch(nutritionServiceProvider));
});

class NutritionDateController extends Notifier<DateTime> {
  @override
  DateTime build() => DateUtils.dateOnly(DateTime.now());

  void previousDay() => state = state.subtract(const Duration(days: 1));

  void nextDay() => state = state.add(const Duration(days: 1));

  void select(DateTime date) => state = DateUtils.dateOnly(date);
}

final nutritionDateProvider =
    NotifierProvider<NutritionDateController, DateTime>(
      NutritionDateController.new,
    );

final nutritionDayProvider = FutureProvider<NutritionDay>((ref) async {
  final date = ref.watch(nutritionDateProvider);
  final result = await ref.watch(nutritionRepositoryProvider).loadDay(date);
  return switch (result) {
    Success<NutritionDay>(:final data) => data,
    Failure<NutritionDay>(:final error) => throw error,
  };
});

final foodCatalogProvider = FutureProvider<FoodCatalog>((ref) async {
  final result = await ref.watch(nutritionRepositoryProvider).loadCatalog();
  return switch (result) {
    Success<FoodCatalog>(:final data) => data,
    Failure<FoodCatalog>(:final error) => throw error,
  };
});
