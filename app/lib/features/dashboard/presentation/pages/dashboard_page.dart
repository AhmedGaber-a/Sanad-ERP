import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/number_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../providers/dashboard_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);

    return AppScaffold(
      title: 'لوحة التحكم',
      currentRoute: AppRoutes.dashboard,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(dashboardSummaryProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث البيانات',
        ),
      ],
      body: summaryAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) {
          final message = error is Failure
              ? error.message
              : 'تعذر تحميل ملخص لوحة التحكم';
          return ErrorView(
            message: message,
            isInDevelopment: error is FeatureNotAvailableFailure,
            onRetry: () => ref.invalidate(dashboardSummaryProvider),
          );
        },
        data: (summary) => _DashboardContent(
          summary: summary,
          onRefresh: () => ref.refresh(dashboardSummaryProvider.future),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.summary,
    required this.onRefresh,
  });

  final DashboardSummary summary;
  final Future<DashboardSummary> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasAnyData = summary.studentsInDevelopment ||
        summary.totalStudents != null ||
        summary.totalSubmissions > 0 ||
        summary.academicStatus != null;

    if (!hasAnyData) {
      return const EmptyView(title: 'لا توجد إحصائيات متاحة حالياً');
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('نظرة عامة', style: textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              AppConstants.instituteName,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900
                    ? 3
                    : constraints.maxWidth >= 560
                        ? 2
                        : 1;
                const spacing = 16.0;
                final cardWidth =
                    (constraints.maxWidth - (columns - 1) * spacing) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: NumberCard(
                        title: 'إجمالي الطلاب',
                        valueText: summary.studentsInDevelopment
                            ? AppConstants.inDevelopmentShort
                            : AppFormatters.formatNumber(
                                summary.totalStudents ?? 0,
                              ),
                        subtitle: summary.studentsInDevelopment
                            ? 'بانتظار تفعيل مسار قائمة الطلاب'
                            : 'عرض قائمة الطلاب المسجلين',
                        icon: Icons.groups_rounded,
                        accentColor: AppColors.info,
                        iconBgColor: AppColors.infoBg,
                        surfaceColor: AppColors.surfaceBlue,
                        onTap: () => context.go(AppRoutes.students),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: NumberCard(
                        title: 'إجمالي التسليمات',
                        valueText:
                            AppFormatters.formatNumber(summary.totalSubmissions),
                        subtitle: 'الفردية والجماعية',
                        icon: Icons.assignment_rounded,
                        accentColor: AppColors.primary,
                        iconBgColor: AppColors.infoBg,
                        surfaceColor: AppColors.surfaceMint,
                        onTap: () => context.go(AppRoutes.submissions),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: NumberCard(
                        title: 'تسليمات بانتظار المراجعة',
                        valueText: AppFormatters.formatNumber(
                          summary.pendingSubmissions,
                        ),
                        subtitle: 'اضغط لفتح قائمة المراجعة',
                        icon: Icons.pending_actions_rounded,
                        accentColor: AppColors.warning,
                        iconBgColor: AppColors.warningBg,
                        surfaceColor: AppColors.surfaceBlue,
                        onTap: () => context.go(
                          '${AppRoutes.submissions}?status=PENDING',
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            if (summary.academicStatus != null) ...[
              _AcademicStatusCard(status: summary.academicStatus!),
              const SizedBox(height: 24),
            ],
            Text('سير العمل اليومي', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _QuickWorkflowTile(
                  title: 'مراجعة التسليمات المعلّقة',
                  subtitle: 'اعتماد الدرجات وإرسال الملاحظات',
                  icon: Icons.assignment_turned_in_rounded,
                  onTap: () => context.go(
                    '${AppRoutes.submissions}?status=PENDING',
                  ),
                ),
                _QuickWorkflowTile(
                  title: 'إدارة الشركات والحالات',
                  subtitle: 'متابعة مراحل العمل والتقييم المهني',
                  icon: Icons.business_rounded,
                  onTap: () => context.go(AppRoutes.companies),
                ),
                _QuickWorkflowTile(
                  title: 'إشراف المجتمع',
                  subtitle: 'اعتماد المنشورات وتقييم قرارات الذكاء',
                  icon: Icons.forum_rounded,
                  onTap: () => context.go(AppRoutes.community),
                ),
                _QuickWorkflowTile(
                  title: 'تذاكر الطلاب',
                  subtitle: 'متابعة التذاكر وتحديث حالتها',
                  icon: Icons.support_agent_rounded,
                  onTap: () => context.go(AppRoutes.tickets),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickWorkflowTile extends StatelessWidget {
  const _QuickWorkflowTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 260,
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(subtitle, style: textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AcademicStatusCard extends StatelessWidget {
  const _AcademicStatusCard({required this.status});

  final AcademicStatusSummary status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.softShadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: AppColors.success,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'حالة الربط الأكاديمي (للقراءة فقط)',
                  style: textTheme.titleMedium,
                ),
              ),
              StatusBadge(code: status.status),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MiniMetricChip(
                label: 'الأقسام الرسمية',
                value: AppFormatters.formatNumber(status.officialFaculties),
              ),
              _MiniMetricChip(
                label: 'المقررات الرسمية',
                value: AppFormatters.formatNumber(status.officialCourses),
              ),
              _MiniMetricChip(
                label: 'الشعب الدراسية',
                value: AppFormatters.formatNumber(
                  status.officialOfferings + status.provisionalOfferings,
                ),
              ),
              _MiniMetricChip(
                label: 'التسجيلات الرسمية',
                value: AppFormatters.formatNumber(status.officialEnrollments),
              ),
              _MiniMetricChip(
                label: 'سجلات المزامنة الأخيرة',
                value: AppFormatters.formatNumber(status.recentAuditsCount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetricChip extends StatelessWidget {
  const _MiniMetricChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
