import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/community_post.dart';
import '../models/community_post_model.dart';

abstract interface class CommunityRemoteDatasource {
  Future<List<CommunityPost>> fetchPosts({required String status});

  Future<String> moderatePost({
    required String id,
    required String action,
    String? note,
  });

  Future<List<ModerationDecisionRecord>> fetchModerationDecisions();

  Future<void> submitAiFeedback({
    required String communityItemId,
    required String decision,
  });
}

class CommunityRemoteDatasourceImpl implements CommunityRemoteDatasource {
  const CommunityRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<CommunityPost>> fetchPosts({required String status}) async {
    final json = await _client.getMap(
      AppConstants.communityPath,
      queryParameters: <String, dynamic>{'status': status},
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => CommunityPostModel.fromJson(e, status: status).entity)
        .toList();
  }

  @override
  Future<String> moderatePost({
    required String id,
    required String action,
    String? note,
  }) async {
    final json = await _client.postMap(
      AppConstants.communityActionPath(id),
      data: <String, dynamic>{
        'action': action,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
    return (json['moderationStatus'] as String? ??
            (action == 'approve' ? 'APPROVED' : 'REMOVED'))
        .trim();
  }

  @override
  Future<List<ModerationDecisionRecord>> fetchModerationDecisions() async {
    final json = await _client.getMap(AppConstants.moderationV2Path);
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => ModerationDecisionModel.fromJson(e).entity)
        .toList();
  }

  @override
  Future<void> submitAiFeedback({
    required String communityItemId,
    required String decision,
  }) async {
    await _client.postMap(
      AppConstants.moderationV2Path,
      data: <String, dynamic>{
        'communityItemId': communityItemId,
        'decision': decision,
      },
    );
  }
}
