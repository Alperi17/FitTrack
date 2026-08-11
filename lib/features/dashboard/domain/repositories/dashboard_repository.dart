import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';

abstract interface class DashboardRepository {
  Future<Result<DashboardSummary>> loadDashboard();

  Future<Result<void>> addWater(int amountMl);
}
