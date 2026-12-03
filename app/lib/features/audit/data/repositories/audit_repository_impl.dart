import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/repositories/audit_repository.dart';
import '../datasources/audit_remote_datasource.dart';

class AuditRepositoryImpl implements AuditRepository {
  const AuditRepositoryImpl(this._remoteDatasource);

  final AuditRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<AuditEntry>>> getAuditLogs({int limit = 20}) async {
    try {
      return Success(await _remoteDatasource.fetchAuditLogs(limit: limit));
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
