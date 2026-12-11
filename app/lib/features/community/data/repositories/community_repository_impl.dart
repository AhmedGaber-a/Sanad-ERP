import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/community_post.dart';
import '../../domain/repositories/community_repository.dart';
import '../datasources/community_remote_datasource.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  const CommunityRepositoryImpl(this._remoteDatasource);

  final CommunityRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<CommunityPost>>> getPosts({
    required String status,
  }) async {
    try {
      final items = await _remoteDatasource.fetchPosts(status: status);
      return Success(items);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<String>> moderatePost({
    required String id,
    required String action,
    String? note,
  }) async {
    try {
      final status = await _remoteDatasource.moderatePost(
        id: id,
        action: action,
        note: note,
      );
      return Success(status);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<List<ModerationDecisionRecord>>>
      getModerationDecisions() async {
    try {
      return Success(await _remoteDatasource.fetchModerationDecisions());
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> submitAiDecisionFeedback({
    required String communityItemId,
    required String decision,
  }) async {
    try {
      await _remoteDatasource.submitAiFeedback(
        communityItemId: communityItemId,
        decision: decision,
      );
      return const Success(null);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
