import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/staff_permission.dart';
import '../models/staff_permission_model.dart';

abstract interface class PermissionsRemoteDatasource {
  Future<List<StaffPermissionItem>> fetchPermissions({String? staffEmail});
}

class PermissionsRemoteDatasourceImpl implements PermissionsRemoteDatasource {
  const PermissionsRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<StaffPermissionItem>> fetchPermissions({
    String? staffEmail,
  }) async {
    final json = await _client.getMap(
      AppConstants.permissionsV2Path,
      queryParameters: <String, dynamic>{
        if (staffEmail != null && staffEmail.isNotEmpty)
          'staffEmail': staffEmail,
      },
    );
    final rawItems = json['items'];
    if (rawItems is List) {
      return rawItems
          .whereType<Map<String, dynamic>>()
          .map((e) => StaffPermissionModel.fromJson(e).entity)
          .toList();
    }
    if (json.containsKey('staffEmail') ||
        json.containsKey('email') ||
        json.containsKey('permissions')) {
      return [StaffPermissionModel.fromJson(json).entity];
    }
    return const [];
  }
}
