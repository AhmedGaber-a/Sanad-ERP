import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_constants.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/repositories/audit_repository.dart';
import '../../domain/usecases/get_audit_logs_usecase.dart';

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) =>
      throw UnimplementedError('auditRepositoryProvider must be overridden'),
);

final getAuditLogsUseCaseProvider = Provider<GetAuditLogsUseCase>(
  (ref) => GetAuditLogsUseCase(ref.watch(auditRepositoryProvider)),
);

final auditLimitProvider =
    StateProvider<int>((ref) => AppConstants.defaultAuditLimit);

final auditLogsProvider =
    FutureProvider.autoDispose<List<AuditEntry>>((ref) async {
  final limit = ref.watch(auditLimitProvider);
  final res = await ref.watch(getAuditLogsUseCaseProvider)(limit: limit);
  return res.when(success: (d) => d, failure: (f) => throw f);
});
