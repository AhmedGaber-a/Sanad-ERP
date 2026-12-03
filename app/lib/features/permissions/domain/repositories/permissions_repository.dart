import '../../../../core/error/failure.dart';
import '../entities/staff_permission.dart';

abstract interface class PermissionsRepository {
  Future<Result<List<StaffPermissionItem>>> getPermissions({
    String? staffEmail,
  });
}
