import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/usecases/get_dashboard_summary_usecase.dart';

/// Overridden at app root so presentation never imports `data`.
final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => throw UnimplementedError(
    'dashboardRepositoryProvider must be overridden',
  ),
);

final getDashboardSummaryUseCaseProvider = Provider<GetDashboardSummaryUseCase>(
  (ref) => GetDashboardSummaryUseCase(ref.watch(dashboardRepositoryProvider)),
);

final dashboardSummaryProvider =
    FutureProvider.autoDispose<DashboardSummary>((ref) async {
  final result = await ref.watch(getDashboardSummaryUseCaseProvider)();
  return result.when(
    success: (data) => data,
    failure: (failure) => throw failure,
  );
});
