import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/submission.dart';
import '../models/submission_model.dart';

abstract interface class SubmissionsRemoteDatasource {
  Future<List<SubmissionItem>> fetchSubmissions({
    required String type,
    required String status,
  });

  Future<String> reviewSubmission({
    required String type,
    required String id,
    required String action,
    int? grade,
    String? feedback,
  });
}

class SubmissionsRemoteDatasourceImpl implements SubmissionsRemoteDatasource {
  const SubmissionsRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<SubmissionItem>> fetchSubmissions({
    required String type,
    required String status,
  }) async {
    final json = await _client.getMap(
      AppConstants.submissionsPath,
      queryParameters: <String, dynamic>{
        'type': type,
        'status': status,
        'limit': AppConstants.maxSubmissionsFetchLimit,
      },
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final resolvedType = (json['type'] as String? ?? type).trim();
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((item) => SubmissionModel.fromJson(item, type: resolvedType).entity)
        .toList();
  }

  @override
  Future<String> reviewSubmission({
    required String type,
    required String id,
    required String action,
    int? grade,
    String? feedback,
  }) async {
    final payload = <String, dynamic>{
      'action': action,
      if (grade != null) 'grade': grade,
      if (feedback != null && feedback.isNotEmpty) 'feedback': feedback,
    };
    final json = await _client.postMap(
      AppConstants.reviewSubmissionPath(type, id),
      data: payload,
    );
    return (json['status'] as String? ??
            (action == 'approve' ? 'APPROVED' : 'REJECTED'))
        .trim();
  }
}
