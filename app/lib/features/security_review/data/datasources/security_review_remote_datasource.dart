import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/security_review.dart';
import '../models/security_review_model.dart';

abstract interface class SecurityReviewRemoteDatasource {
  Future<List<SecurityReview>> fetchReviews({String? submissionId});

  Future<SecurityReview> createReview({
    required String submissionId,
    required String result,
    String? notes,
  });
}

class SecurityReviewRemoteDatasourceImpl
    implements SecurityReviewRemoteDatasource {
  const SecurityReviewRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<SecurityReview>> fetchReviews({String? submissionId}) async {
    final json = await _client.getMap(
      AppConstants.securityReviewsV2Path,
      queryParameters: <String, dynamic>{
        if (submissionId != null && submissionId.isNotEmpty)
          'submissionId': submissionId,
      },
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => SecurityReviewModel.fromJson(e).entity)
        .toList();
  }

  @override
  Future<SecurityReview> createReview({
    required String submissionId,
    required String result,
    String? notes,
  }) async {
    final json = await _client.postMap(
      AppConstants.securityReviewsV2Path,
      data: <String, dynamic>{
        'submissionId': submissionId,
        'result': result,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return SecurityReviewModel.fromJson(json).entity;
  }
}
