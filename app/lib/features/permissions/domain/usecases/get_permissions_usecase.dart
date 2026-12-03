import '../../../../core/error/failure.dart';
import '../entities/staff_permission.dart';
import '../repositories/permissions_repository.dart';

class GetPermissionsUseCase {
  const GetPermissionsUseCase(this._repository);

  final PermissionsRepository _repository;

  Future<Result<List<StaffPermissionItem>>> call({String? staffEmail}) =>
      _repository.getPermissions(staffEmail: staffEmail?.trim());
}
