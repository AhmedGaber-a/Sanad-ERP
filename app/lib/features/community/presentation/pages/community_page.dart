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
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'إشراف المجتمع',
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
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('حالة المنشور:', style: textTheme.labelLarge),
                for (final (code, label) in const [
                  ('PENDING', 'بانتظار المراجعة'),
                  ('APPROVED', 'مقبول'),
                  ('REMOVED', 'محذوف'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: selectedStatus == code,
                    selectedColor: AppColors.surfaceBlue,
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
          const SizedBox(height: 12),
          Text(post.content, style: textTheme.bodyMedium),
          if (post.moderationNote != null &&
              post.moderationNote!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'قرار / ملاحظة الإشراف الآلي: ${post.moderationNote}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
          if (decisions.isNotEmpty) ...[
            const SizedBox(height: 10),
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
          const SizedBox(height: 14),
          Builder(
            builder: (context) {
              final alreadyRatedByMe = currentEmail.isNotEmpty &&
                  decisions.any(
                    (d) => d.byStaff.toLowerCase() == currentEmail,
                  );
              return Wrap(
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
              );
            },
          ),
        ],
      ),
    );
  }
}
