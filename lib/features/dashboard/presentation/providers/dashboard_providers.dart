import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/dashboard/data/repositories/supabase_dashboard_repository.dart';
import 'package:fittrack/features/dashboard/data/services/dashboard_service.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService(ref.watch(supabaseClientProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return SupabaseDashboardRepository(ref.watch(dashboardServiceProvider));
});

final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) async {
  final result = await ref.watch(dashboardRepositoryProvider).loadDashboard();
  return switch (result) {
    Success<DashboardSummary>(:final data) => data,
    Failure<DashboardSummary>(:final error) => throw error,
  };
});
