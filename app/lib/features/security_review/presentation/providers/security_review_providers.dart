import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/security_review.dart';
import '../../domain/repositories/security_review_repository.dart';
import '../../domain/usecases/security_review_usecases.dart';

final securityReviewRepositoryProvider = Provider<SecurityReviewRepository>(
  (ref) => throw UnimplementedError(
    'securityReviewRepositoryProvider must be overridden',
  ),
);

final getSecurityReviewsUseCaseProvider = Provider<GetSecurityReviewsUseCase>(
  (ref) => GetSecurityReviewsUseCase(
    ref.watch(securityReviewRepositoryProvider),
  ),
);

final submitSecurityReviewUseCaseProvider =
    Provider<SubmitSecurityReviewUseCase>(
  (ref) => SubmitSecurityReviewUseCase(
    ref.watch(securityReviewRepositoryProvider),
  ),
);

final securityFilterSubmissionIdProvider = StateProvider<String>((ref) => '');

final securityReviewsListProvider =
    FutureProvider.autoDispose<List<SecurityReview>>((ref) async {
  final submissionId = ref.watch(securityFilterSubmissionIdProvider);
  final res = await ref.watch(getSecurityReviewsUseCaseProvider)(
    submissionId: submissionId,
  );
  return res.when(success: (d) => d, failure: (f) => throw f);
});

final securityReviewSubmittingProvider = StateProvider<bool>((ref) => false);

final securityReviewActionsProvider = Provider<SecurityReviewActionsController>(
  (ref) => SecurityReviewActionsController(ref),
);

class SecurityReviewActionsController {
  const SecurityReviewActionsController(this._ref);

  final Ref _ref;

  Future<(bool, String)> submit({
    required String submissionId,
    required String result,
    String? notes,
  }) async {
    _ref.read(securityReviewSubmittingProvider.notifier).state = true;
    try {
      final res = await _ref.read(submitSecurityReviewUseCaseProvider)(
        submissionId: submissionId,
        result: result,
        notes: notes,
      );
      final outcome = res.when(
        success: (_) {
          _ref.invalidate(securityReviewsListProvider);
          return (true, 'تم حفظ نتيجة الفحص الأمني بنجاح');
        },
        failure: (f) => (false, f.message),
      );
      return outcome;
    } finally {
      _ref.read(securityReviewSubmittingProvider.notifier).state = false;
    }
  }
}
