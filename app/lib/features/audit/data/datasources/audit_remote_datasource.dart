import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/audit_entry.dart';
import '../models/audit_entry_model.dart';

abstract interface class AuditRemoteDatasource {
  Future<List<AuditEntry>> fetchAuditLogs({required int limit});
}

class AuditRemoteDatasourceImpl implements AuditRemoteDatasource {
  const AuditRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<AuditEntry>> fetchAuditLogs({required int limit}) async {
    final json = await _client.getMap(
      AppConstants.auditV2Path,
      queryParameters: <String, dynamic>{'limit': limit},
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => AuditEntryModel.fromJson(e).entity)
        .toList();
  }
}
