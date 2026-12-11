import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/community_post.dart';
import '../../domain/repositories/community_repository.dart';
import '../../domain/usecases/community_usecases.dart';

final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => throw UnimplementedError(
    'communityRepositoryProvider must be overridden',
  ),
);

final getCommunityPostsUseCaseProvider = Provider<GetCommunityPostsUseCase>(
  (ref) => GetCommunityPostsUseCase(ref.watch(communityRepositoryProvider)),
);

final moderateCommunityPostUseCaseProvider =
    Provider<ModerateCommunityPostUseCase>(
  (ref) =>
      ModerateCommunityPostUseCase(ref.watch(communityRepositoryProvider)),
);

final submitModerationFeedbackUseCaseProvider =
    Provider<SubmitModerationFeedbackUseCase>(
  (ref) =>
      SubmitModerationFeedbackUseCase(ref.watch(communityRepositoryProvider)),
);

final getModerationDecisionsUseCaseProvider =
    Provider<GetModerationDecisionsUseCase>(
  (ref) =>
      GetModerationDecisionsUseCase(ref.watch(communityRepositoryProvider)),
);

final communityStatusFilterProvider = StateProvider<String>((ref) => 'PENDING');

final communityPostsProvider =
    FutureProvider.autoDispose<List<CommunityPost>>((ref) async {
  final status = ref.watch(communityStatusFilterProvider);
  final result =
      await ref.watch(getCommunityPostsUseCaseProvider)(status: status);
  return result.when(
    success: (items) => items,
    failure: (failure) => throw failure,
  );
});

final moderationDecisionsProvider =
    FutureProvider.autoDispose<Map<String, List<ModerationDecisionRecord>>>(
        (ref) async {
  final result = await ref.watch(getModerationDecisionsUseCaseProvider)();
  return result.when(
    success: (items) {
      final grouped = <String, List<ModerationDecisionRecord>>{};
      for (final item in items) {
        grouped.putIfAbsent(item.communityItemId, () => []).add(item);
      }
      return grouped;
    },
    failure: (_) => const <String, List<ModerationDecisionRecord>>{},
  );
});

final communityActionBusyProvider = StateProvider<bool>((ref) => false);

final communityActionsControllerProvider =
    Provider<CommunityActionsController>((ref) {
  return CommunityActionsController(ref);
});

class CommunityActionsController {
  const CommunityActionsController(this._ref);

  final Ref _ref;

  Future<(bool, String)> moderate({
    required String id,
    required String action,
    String? note,
  }) async {
    _ref.read(communityActionBusyProvider.notifier).state = true;
    try {
      final result = await _ref.read(moderateCommunityPostUseCaseProvider)(
        id: id,
        action: action,
        note: note,
      );
      final outcome = result.when(
        success: (_) {
          _ref.invalidate(communityPostsProvider);
          return (true, 'تم تنفيذ إجراء الإشراف بنجاح');
        },
        failure: (failure) => (false, failure.message),
      );
      return outcome;
    } finally {
      _ref.read(communityActionBusyProvider.notifier).state = false;
    }
  }

  Future<(bool, String)> rateAiDecision({
    required String communityItemId,
    required String decision,
  }) async {
    _ref.read(communityActionBusyProvider.notifier).state = true;
    try {
      final result =
          await _ref.read(submitModerationFeedbackUseCaseProvider)(
        communityItemId: communityItemId,
        decision: decision,
      );
      final outcome = result.when(
        success: (_) {
          _ref.invalidate(moderationDecisionsProvider);
          return (true, 'تم تسجيل تقييم قرار الذكاء الاصطناعي');
        },
        failure: (failure) => (false, failure.message),
      );
      return outcome;
    } finally {
      _ref.read(communityActionBusyProvider.notifier).state = false;
    }
  }
}
