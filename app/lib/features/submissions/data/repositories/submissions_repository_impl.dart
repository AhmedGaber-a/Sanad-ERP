import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/submission.dart';
import '../../domain/repositories/submissions_repository.dart';
import '../datasources/submissions_remote_datasource.dart';

class SubmissionsRepositoryImpl implements SubmissionsRepository {
  const SubmissionsRepositoryImpl(this._remoteDatasource);

  final SubmissionsRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<SubmissionItem>>> getSubmissions({
    required String type,
    required String status,
  }) async {
    try {
      final items = await _remoteDatasource.fetchSubmissions(
        type: type,
        status: status,
      );
      return Success(items);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<String>> reviewSubmission({
    required String type,
    required String id,
    required String action,
    int? grade,
    String? feedback,
  }) async {
    try {
      final status = await _remoteDatasource.reviewSubmission(
        type: type,
        id: id,
        action: action,
        grade: grade,
        feedback: feedback,
      );
      return Success(status);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
