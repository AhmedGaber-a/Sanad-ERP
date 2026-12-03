import '../../../../core/error/failure.dart';
import '../entities/audit_entry.dart';
import '../repositories/audit_repository.dart';

class GetAuditLogsUseCase {
  const GetAuditLogsUseCase(this._repository);

  final AuditRepository _repository;

  Future<Result<List<AuditEntry>>> call({int limit = 20}) {
    final bounded = limit.clamp(1, 200);
    return _repository.getAuditLogs(limit: bounded);
  }
}
