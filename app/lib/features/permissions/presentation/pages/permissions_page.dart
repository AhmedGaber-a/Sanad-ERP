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
import '../providers/permissions_providers.dart';

class PermissionsPage extends ConsumerWidget {
  const PermissionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permsAsync = ref.watch(permissionsListProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'الصلاحيات (عرض فقط)',
      subtitle: 'مراجعة صلاحيات حسابات موظفي النظام الإداري',
      currentRoute: AppRoutes.permissions,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(permissionsListProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        children: [
          PageToolbar(
            title: 'سجل صلاحيات الموظفين',
            countLabel: permsAsync.maybeWhen(
              data: (items) =>
                  'الإجمالي: ${AppFormatters.formatNumber(items.length)}',
              orElse: () => null,
            ),
          ),
          Expanded(
            child: permsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : 'تعذر تحميل صلاحيات الموظفين',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(permissionsListProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد صلاحيات مسجلة للعرض',
                    icon: Icons.admin_panel_settings_rounded,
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
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceBlue,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.staffEmail.isEmpty
                                      ? 'حساب الموظف'
                                      : item.staffEmail,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              if (item.role.isNotEmpty)
                                StatusBadge(
                                  code: 'APPROVED',
                                  customLabel:
                                      AppFormatters.staffRoleLabel(item.role),
                                  tone: StatusTone.info,
                                ),
                            ],
                          ),
                          if (item.grantedBy != null &&
                              item.grantedBy!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'منحها: ${item.grantedBy} • ${AppFormatters.formatDate(item.createdAt)}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: 12),
                          if (item.permissions.isEmpty)
                            Text(
                              'لا توجد صلاحيات مخصصة',
                              style: textTheme.bodySmall,
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: item.permissions
                                  .map(
                                    (p) => Chip(
                                      backgroundColor: AppColors.surfaceBlue,
                                      label: Text(p, style: textTheme.bodySmall),
                                    ),
                                  )
                                  .toList(),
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
