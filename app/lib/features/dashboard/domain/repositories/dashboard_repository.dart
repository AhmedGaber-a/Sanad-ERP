import '../../../../core/error/failure.dart';
import '../entities/dashboard_summary.dart';

abstract interface class DashboardRepository {
  Future<Result<DashboardSummary>> getSummary();
}
