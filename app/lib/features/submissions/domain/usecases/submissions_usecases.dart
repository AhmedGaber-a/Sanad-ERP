import '../../../../core/error/failure.dart';
import '../entities/submission.dart';
import '../repositories/submissions_repository.dart';

class GetSubmissionsUseCase {
  const GetSubmissionsUseCase(this._repository);

  final SubmissionsRepository _repository;

  Future<Result<List<SubmissionItem>>> call({
    required String type,
    required String status,
  }) =>
      _repository.getSubmissions(type: type, status: status);
}

class ReviewSubmissionUseCase {
  const ReviewSubmissionUseCase(this._repository);

  final SubmissionsRepository _repository;

  Future<Result<String>> call({
    required String type,
    required String id,
    required String action,
    int? grade,
    String? feedback,
  }) {
    if (action != 'approve' && action != 'reject') {
      return Future.value(
        const Err(ValidationFailure('يرجى اختيار قرار صحيح للمراجعة')),
      );
    }
    if (action == 'approve' && (grade == null || grade < 0 || grade > 100)) {
      return Future.value(
        const Err(
          ValidationFailure('عند القبول يجب إدخال درجة صحيحة بين ٠ و ١٠٠'),
        ),
      );
    }
    return _repository.reviewSubmission(
      type: type,
      id: id,
      action: action,
      grade: grade,
      feedback: feedback?.trim(),
    );
  }
}
