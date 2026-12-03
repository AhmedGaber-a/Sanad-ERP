import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._remoteDatasource);

  final DashboardRemoteDatasource _remoteDatasource;

  @override
  Future<Result<DashboardSummary>> getSummary() async {
    try {
      final summary = await _remoteDatasource.fetchSummary();
      return Success(summary);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
