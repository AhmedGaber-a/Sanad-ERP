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
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Text('عدد السجلات:', style: textTheme.labelLarge),
                const SizedBox(width: 10),
                for (final count in const [20, 50, 200]) ...[
                  ChoiceChip(
                    label: Text(AppFormatters.formatNumber(count)),
                    selected: limit == count,
                    selectedColor: AppColors.surfaceBlue,
                    onSelected: (_) {
                      ref.read(auditLimitProvider.notifier).state = count;
                    },
                  ),
                  const SizedBox(width: 8),
                ],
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
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBlue,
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
                          const SizedBox(height: 6),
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
