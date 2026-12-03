import '../../../../core/error/failure.dart';
import '../entities/submission.dart';

abstract interface class SubmissionsRepository {
  Future<Result<List<SubmissionItem>>> getSubmissions({
    required String type,
    required String status,
  });

  Future<Result<String>> reviewSubmission({
    required String type,
    required String id,
    required String action,
    int? grade,
    String? feedback,
  });
}
