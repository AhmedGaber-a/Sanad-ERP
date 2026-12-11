import '../../../../core/error/failure.dart';
import '../entities/community_post.dart';

abstract interface class CommunityRepository {
  Future<Result<List<CommunityPost>>> getPosts({required String status});

  Future<Result<String>> moderatePost({
    required String id,
    required String action,
    String? note,
  });

  Future<Result<List<ModerationDecisionRecord>>> getModerationDecisions();

  Future<Result<void>> submitAiDecisionFeedback({
    required String communityItemId,
    required String decision,
  });
}
