import '../../../../core/error/failure.dart';
import '../entities/security_review.dart';
import '../repositories/security_review_repository.dart';

class GetSecurityReviewsUseCase {
  const GetSecurityReviewsUseCase(this._repository);

  final SecurityReviewRepository _repository;

  Future<Result<List<SecurityReview>>> call({String? submissionId}) =>
      _repository.getReviews(submissionId: submissionId?.trim());
}

class SubmitSecurityReviewUseCase {
  const SubmitSecurityReviewUseCase(this._repository);

  final SecurityReviewRepository _repository;

  Future<Result<SecurityReview>> call({
    required String submissionId,
    required String result,
    String? notes,
  }) {
    if (submissionId.trim().isEmpty) {
      return Future.value(
        const Err(ValidationFailure('يرجى إدخال معرّف التسليم')),
      );
    }
    if (result != 'PASSED' && result != 'ISSUE') {
      return Future.value(
        const Err(ValidationFailure('يرجى اختيار نتيجة الفحص الأمني')),
      );
    }
    return _repository.submitReview(
      submissionId: submissionId.trim(),
      result: result,
      notes: notes?.trim(),
    );
  }
}
