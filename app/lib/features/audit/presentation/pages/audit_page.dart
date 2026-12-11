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
import '../../../../core/widgets/surface_card.dart';
import '../providers/audit_providers.dart';

class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limit = ref.watch(auditLimitProvider);
    final logsAsync = ref.watch(auditLogsProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'سجل التدقيق',
      subtitle: 'تتبّع جميع العمليات الإدارية المسجلة بالمنفّذ والوقت',
      currentRoute: AppRoutes.audit,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(auditLogsProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        children: [
          PageToolbar(
            title: 'آخر العمليات المسجلة',
            countLabel: logsAsync.maybeWhen(
              data: (items) =>
                  'السجلات: ${AppFormatters.formatNumber(items.length)}',
              orElse: () => null,
            ),
            bottom: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('الحد الأقصى للعرض:', style: textTheme.labelLarge),
                for (final count in const [20, 50, 200])
                  ChoiceChip(
                    label: Text(AppFormatters.formatNumber(count)),
                    selected: limit == count,
                    onSelected: (_) {
                      ref.read(auditLimitProvider.notifier).state = count;
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: logsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message:
                    error is Failure ? error.message : 'تعذر تحميل سجل التدقيق',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(auditLogsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد سجلات تدقيق حالياً',
                    icon: Icons.history_rounded,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = items[index];
                    return SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceBlue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.history_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.action,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Text(
                                AppFormatters.formatDateTime(entry.createdAt),
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'المنفّذ: ${entry.actor}',
                            style: textTheme.bodyMedium,
                          ),
                          if (entry.target != null &&
                              entry.target!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'الهدف: ${entry.target}',
                              style: textTheme.bodySmall,
                            ),
                          ],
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
