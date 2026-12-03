import '../../../../core/error/failure.dart';
import '../entities/security_review.dart';

abstract interface class SecurityReviewRepository {
  Future<Result<List<SecurityReview>>> getReviews({String? submissionId});

  Future<Result<SecurityReview>> submitReview({
    required String submissionId,
    required String result,
    String? notes,
  });
}
