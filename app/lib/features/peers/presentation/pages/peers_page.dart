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
      subtitle: 'متابعة جلسات التعليم وتبادل المهارات بين الطلاب',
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
          PageToolbar(
            title: 'سجلات تبادل المهارات',
            countLabel: peersAsync.maybeWhen(
              data: (items) =>
                  'الإجمالي: ${AppFormatters.formatNumber(items.length)}',
              orElse: () => null,
            ),
            bottom: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (value, label) in const <(String?, String)>[
                  (null, 'الكل'),
                  ('PASSED', 'ناجح'),
                  ('EXAM_PENDING', 'بانتظار الاختبار'),
                  ('FAILED', 'لم يجتز'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: selectedStatus == value,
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
                    return SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceMint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.handshake_rounded,
                                  color: AppColors.success,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.skill,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(code: item.status),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DetailFieldRow(
                            icon: Icons.school_rounded,
                            label: 'المُعلِّم',
                            value: '${item.teacherName} (${item.teacherCollege})',
                          ),
                          DetailFieldRow(
                            icon: Icons.person_outline_rounded,
                            label: 'المتعلِّم',
                            value: '${item.learnerName} (${item.learnerCollege})',
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 16,
                            runSpacing: 6,
                            children: [
                              Text(
                                'المحاولات: ${AppFormatters.formatNumber(item.attempts)}',
                                style: textTheme.bodySmall,
                              ),
                              if (item.score != null)
                                Text(
                                  'النتيجة: ${AppFormatters.formatNumber(item.score!)}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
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
