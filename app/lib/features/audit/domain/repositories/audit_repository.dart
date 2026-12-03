import '../../../../core/error/failure.dart';
import '../entities/audit_entry.dart';

abstract interface class AuditRepository {
  Future<Result<List<AuditEntry>>> getAuditLogs({int limit = 20});
}
