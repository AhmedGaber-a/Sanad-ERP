import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/security_review.dart';
import '../../domain/repositories/security_review_repository.dart';
import '../datasources/security_review_remote_datasource.dart';

class SecurityReviewRepositoryImpl implements SecurityReviewRepository {
  const SecurityReviewRepositoryImpl(this._remoteDatasource);

  final SecurityReviewRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<SecurityReview>>> getReviews({
    String? submissionId,
  }) async {
    try {
      return Success(
        await _remoteDatasource.fetchReviews(submissionId: submissionId),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<SecurityReview>> submitReview({
    required String submissionId,
    required String result,
    String? notes,
  }) async {
    try {
      return Success(
        await _remoteDatasource.createReview(
          submissionId: submissionId,
          result: result,
          notes: notes,
        ),
      );
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
