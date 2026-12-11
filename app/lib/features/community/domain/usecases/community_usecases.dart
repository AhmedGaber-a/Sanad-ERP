import '../../../../core/error/failure.dart';
import '../entities/community_post.dart';
import '../repositories/community_repository.dart';

class GetCommunityPostsUseCase {
  const GetCommunityPostsUseCase(this._repository);

  final CommunityRepository _repository;

  Future<Result<List<CommunityPost>>> call({required String status}) =>
      _repository.getPosts(status: status);
}

class ModerateCommunityPostUseCase {
  const ModerateCommunityPostUseCase(this._repository);

  final CommunityRepository _repository;

  Future<Result<String>> call({
    required String id,
    required String action,
    String? note,
  }) {
    if (action != 'approve' && action != 'remove') {
      return Future.value(
        const Err(ValidationFailure('إجراء الإشراف غير صالح')),
      );
    }
    return _repository.moderatePost(
      id: id,
      action: action,
      note: note?.trim(),
    );
  }
}

class GetModerationDecisionsUseCase {
  const GetModerationDecisionsUseCase(this._repository);

  final CommunityRepository _repository;

  Future<Result<List<ModerationDecisionRecord>>> call() =>
      _repository.getModerationDecisions();
}

class SubmitModerationFeedbackUseCase {
  const SubmitModerationFeedbackUseCase(this._repository);

  final CommunityRepository _repository;

  Future<Result<void>> call({
    required String communityItemId,
    required String decision,
  }) {
    if (decision != 'CORRECT' && decision != 'WRONG') {
      return Future.value(
        const Err(ValidationFailure('تقييم قرار الذكاء الاصطناعي غير صالح')),
      );
    }
    return _repository.submitAiDecisionFeedback(
      communityItemId: communityItemId,
      decision: decision,
    );
  }
}
