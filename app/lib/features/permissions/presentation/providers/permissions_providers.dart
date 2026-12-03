import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/staff_permission.dart';
import '../../domain/repositories/permissions_repository.dart';
import '../../domain/usecases/get_permissions_usecase.dart';

final permissionsRepositoryProvider = Provider<PermissionsRepository>(
  (ref) => throw UnimplementedError(
    'permissionsRepositoryProvider must be overridden',
  ),
);

final getPermissionsUseCaseProvider = Provider<GetPermissionsUseCase>(
  (ref) => GetPermissionsUseCase(ref.watch(permissionsRepositoryProvider)),
);

final permissionsListProvider =
    FutureProvider.autoDispose<List<StaffPermissionItem>>((ref) async {
  final email = ref.watch(authControllerProvider).session?.email;
  final res = await ref.watch(getPermissionsUseCaseProvider)(
    staffEmail: email,
  );
  return res.when(success: (d) => d, failure: (f) => throw f);
});
