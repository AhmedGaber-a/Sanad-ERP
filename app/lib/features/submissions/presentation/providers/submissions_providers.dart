import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../domain/entities/submission.dart';
import '../../domain/repositories/submissions_repository.dart';
import '../../domain/usecases/submissions_usecases.dart';

/// Overridden at app root so presentation never imports `data`.
final submissionsRepositoryProvider = Provider<SubmissionsRepository>(
  (ref) => throw UnimplementedError(
    'submissionsRepositoryProvider must be overridden',
  ),
);

final getSubmissionsUseCaseProvider = Provider<GetSubmissionsUseCase>(
  (ref) => GetSubmissionsUseCase(ref.watch(submissionsRepositoryProvider)),
);

final reviewSubmissionUseCaseProvider = Provider<ReviewSubmissionUseCase>(
  (ref) => ReviewSubmissionUseCase(ref.watch(submissionsRepositoryProvider)),
);

class SubmissionsFilter {
  const SubmissionsFilter({
    this.type = 'solo',
    this.status = 'PENDING',
  });

  final String type;
  final String status;

  SubmissionsFilter copyWith({String? type, String? status}) {
    return SubmissionsFilter(
      type: type ?? this.type,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubmissionsFilter &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          status == other.status;

  @override
  int get hashCode => Object.hash(type, status);
}

final submissionsFilterProvider = StateProvider<SubmissionsFilter>(
  (ref) => const SubmissionsFilter(),
);

final submissionsListProvider =
    FutureProvider.autoDispose<List<SubmissionItem>>((ref) async {
  final filter = ref.watch(submissionsFilterProvider);
  final result = await ref.watch(getSubmissionsUseCaseProvider)(
    type: filter.type,
    status: filter.status,
  );
  return result.when(
    success: (items) => items,
    failure: (failure) => throw failure,
  );
});

/// Combined solo + team submissions directory used by Security Review pickers
/// so staff pick submissions by project and student name instead of typing IDs.
final submissionsDirectoryProvider =
    FutureProvider.autoDispose<List<SubmissionItem>>((ref) async {
  final useCase = ref.watch(getSubmissionsUseCaseProvider);
  final results = await Future.wait([
    useCase(type: 'solo', status: 'PENDING'),
    useCase(type: 'team', status: 'PENDING'),
    useCase(type: 'solo', status: 'APPROVED'),
    useCase(type: 'team', status: 'APPROVED'),
  ]);
  final combined = <SubmissionItem>[];
  for (final res in results) {
    res.when(
      success: combined.addAll,
      failure: (_) {},
    );
  }
  return combined;
});

final submissionReviewSubmittingProvider = StateProvider<bool>((ref) => false);

final submissionReviewControllerProvider =
    Provider<SubmissionReviewController>((ref) {
  return SubmissionReviewController(ref);
});

class SubmissionReviewController {
  const SubmissionReviewController(this._ref);

  final Ref _ref;

  Future<(bool, String?)> submitReview({
    required String type,
    required String id,
    required String action,
    int? grade,
    String? feedback,
  }) async {
    _ref.read(submissionReviewSubmittingProvider.notifier).state = true;
    try {
      final result = await _ref.read(reviewSubmissionUseCaseProvider)(
        type: type,
        id: id,
        action: action,
        grade: grade,
        feedback: feedback,
      );
      final outcome = result.when(
        success: (_) {
          _ref.invalidate(submissionsListProvider);
          _ref.invalidate(dashboardSummaryProvider);
          return (true, null);
        },
        failure: (failure) => (false, failure.message),
      );
      return outcome;
    } finally {
      _ref.read(submissionReviewSubmittingProvider.notifier).state = false;
    }
  }
}
