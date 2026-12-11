import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/community_post.dart';
import '../providers/community_providers.dart';

class CommunityPage extends ConsumerWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStatus = ref.watch(communityStatusFilterProvider);
    final postsAsync = ref.watch(communityPostsProvider);
    final decisionsByPost =
        ref.watch(moderationDecisionsProvider).valueOrNull ??
            const <String, List<ModerationDecisionRecord>>{};
    final currentEmail =
        ref.watch(authControllerProvider).session?.email.toLowerCase() ?? '';
    final isBusy = ref.watch(communityActionBusyProvider);

    return AppScaffold(
      title: 'إشراف المجتمع',
      subtitle: 'مراجعة المنشورات وتقييم دقة قرارات الإشراف الآلي',
      currentRoute: AppRoutes.community,
      actions: [
        IconButton(
          onPressed: () {
            ref.invalidate(communityPostsProvider);
            ref.invalidate(moderationDecisionsProvider);
          },
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageToolbar(
            title: 'المنشورات',
            countLabel: postsAsync.maybeWhen(
              data: (posts) =>
                  'الإجمالي: ${AppFormatters.formatNumber(posts.length)}',
              orElse: () => null,
            ),
            bottom: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (code, label) in const [
                  ('PENDING', 'بانتظار المراجعة'),
                  ('APPROVED', 'مقبول'),
                  ('REMOVED', 'محذوف'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: selectedStatus == code,
                    onSelected: (_) {
                      ref.read(communityStatusFilterProvider.notifier).state =
                          code;
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: postsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : 'تعذر تحميل منشورات المجتمع',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(communityPostsProvider),
              ),
              data: (posts) {
                if (posts.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد منشورات في هذا التصنيف',
                    icon: Icons.forum_rounded,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: posts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return _PostCard(
                      post: post,
                      decisions: decisionsByPost[post.id] ?? const [],
                      currentEmail: currentEmail,
                      isBusy: isBusy,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PostCard extends ConsumerWidget {
  const _PostCard({
    required this.post,
    required this.decisions,
    required this.currentEmail,
    required this.isBusy,
  });

  final CommunityPost post;
  final List<ModerationDecisionRecord> decisions;
  final String currentEmail;
  final bool isBusy;

  Future<void> _moderate(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    final noteController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          action == 'approve' ? 'اعتماد المنشور' : 'إزالة المنشور',
        ),
        content: TextField(
          controller: noteController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'ملاحظة (اختياري)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    final note = noteController.text;
    noteController.dispose();
    if (confirmed != true || !context.mounted) return;

    final (_, msg) = await ref
        .read(communityActionsControllerProvider)
        .moderate(id: post.id, action: action, note: note);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _rateAi(
    BuildContext context,
    WidgetRef ref,
    String decision,
  ) async {
    final (_, msg) = await ref
        .read(communityActionsControllerProvider)
        .rateAiDecision(
          communityItemId: post.id,
          decision: decision,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final alreadyRatedByMe = currentEmail.isNotEmpty &&
        decisions.any((d) => d.byStaff.toLowerCase() == currentEmail);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorName, style: textTheme.titleMedium),
                    Text(
                      '${post.authorCollege} • ${AppFormatters.formatDateTime(post.createdAt)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(code: post.status),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            post.content,
            style: textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
          if (post.moderationNote != null &&
              post.moderationNote!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.smart_toy_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'قرار / ملاحظة الإشراف الآلي: ${post.moderationNote}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (decisions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: decisions
                  .map(
                    (d) => StatusBadge(
                      code: d.decision,
                      customLabel:
                          '${AppFormatters.statusLabel(d.decision)} (${d.byStaff})',
                    ),
                  )
                  .toList(),
            ),
          ],
          const Divider(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (post.status != 'APPROVED')
                    OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _moderate(context, ref, 'approve'),
                      icon: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        size: 18,
                      ),
                      label: const Text('اعتماد المنشور'),
                    ),
                  if (post.status != 'REMOVED')
                    OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _moderate(context, ref, 'remove'),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 18,
                      ),
                      label: const Text('إزالة المنشور'),
                    ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: (isBusy || alreadyRatedByMe)
                        ? null
                        : () => _rateAi(context, ref, 'CORRECT'),
                    icon: const Icon(
                      Icons.thumb_up_rounded,
                      color: AppColors.success,
                      size: 18,
                    ),
                    label: const Text('قرار صحيح'),
                  ),
                  OutlinedButton.icon(
                    onPressed: (isBusy || alreadyRatedByMe)
                        ? null
                        : () => _rateAi(context, ref, 'WRONG'),
                    icon: const Icon(
                      Icons.thumb_down_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                    label: const Text('قرار خاطئ'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
