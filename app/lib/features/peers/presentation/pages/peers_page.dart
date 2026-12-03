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
import '../providers/peers_providers.dart';

class PeersPage extends ConsumerWidget {
  const PeersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStatus = ref.watch(peersStatusFilterProvider);
    final peersAsync = ref.watch(peersListProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'تبادل المهارات (عرض فقط)',
      currentRoute: AppRoutes.peers,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(peersListProvider),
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
                Text('الحالة:', style: textTheme.labelLarge),
                for (final (value, label) in const <(String?, String)>[
                  (null, 'الكل'),
                  ('PASSED', 'ناجح'),
                  ('EXAM_PENDING', 'بانتظار الاختبار'),
                  ('FAILED', 'لم يجتز'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: selectedStatus == value,
                    selectedColor: AppColors.surfaceBlue,
                    onSelected: (_) {
                      ref.read(peersStatusFilterProvider.notifier).state =
                          value;
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: peersAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : 'تعذر تحميل بيانات تبادل المهارات',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(peersListProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد سجلات تبادل مهارات مطابقة',
                    icon: Icons.handshake_rounded,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMint,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.skill,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(code: item.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'المُعلِّم: ${item.teacherName} (${item.teacherCollege})',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'المتعلِّم: ${item.learnerName} (${item.learnerCollege})',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 16,
                            children: [
                              Text(
                                'المحاولات: ${AppFormatters.formatNumber(item.attempts)}',
                                style: textTheme.bodySmall,
                              ),
                              if (item.score != null)
                                Text(
                                  'النتيجة: ${AppFormatters.formatNumber(item.score!)}',
                                  style: textTheme.bodySmall,
                                ),
                              Text(
                                'التاريخ: ${AppFormatters.formatDate(item.createdAt)}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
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
