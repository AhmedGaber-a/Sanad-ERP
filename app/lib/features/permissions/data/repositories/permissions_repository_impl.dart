import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/staff_permission.dart';
import '../../domain/repositories/permissions_repository.dart';
import '../datasources/permissions_remote_datasource.dart';

class PermissionsRepositoryImpl implements PermissionsRepository {
  const PermissionsRepositoryImpl(this._remoteDatasource);

  final PermissionsRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<StaffPermissionItem>>> getPermissions({
    String? staffEmail,
  }) async {
    try {
      return Success(
        await _remoteDatasource.fetchPermissions(staffEmail: staffEmail),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
