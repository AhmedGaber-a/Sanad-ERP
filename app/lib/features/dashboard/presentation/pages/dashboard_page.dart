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
import '../../../../core/widgets/surface_card.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../providers/dashboard_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);

    return AppScaffold(
      title: 'لوحة التحكم',
      subtitle: 'نظرة تنفيذية مباشرة على عمليات المنصة',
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

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({
    required this.summary,
    required this.onRefresh,
  });

  final DashboardSummary summary;
  final Future<DashboardSummary> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(authControllerProvider).session;

    final hasAnyData = summary.studentsInDevelopment ||
        summary.totalStudents != null ||
        summary.totalSubmissions > 0 ||
        summary.academicStatus != null;

    if (!hasAnyData) {
      return const EmptyView(title: 'لا توجد إحصائيات متاحة حالياً');
    }

    final totalSubs = summary.totalSubmissions;
    final pendingSubs = summary.pendingSubmissions.clamp(0, totalSubs);
    final reviewedSubs = (totalSubs - pendingSubs).clamp(0, totalSubs);
    final reviewedRatio = totalSubs > 0 ? reviewedSubs / totalSubs : 0.0;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SurfaceCard(
              backgroundColor: AppColors.surfaceBlue,
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.waving_hand_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (session?.email.isNotEmpty ?? false)
                                ? 'مرحباً، ${session!.email}'
                                : 'مركز إدارة العمليات — سند',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConstants.instituteName,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (summary.academicStatus != null)
                        StatusBadge(code: summary.academicStatus!.status),
                      ElevatedButton.icon(
                        onPressed: () => context.go(
                          '${AppRoutes.submissions}?status=PENDING',
                        ),
                        icon: const Icon(
                          Icons.pending_actions_rounded,
                          size: 18,
                        ),
                        label: const Text('مراجعة المعلّق'),
                      ),
                    ],
                  ),
                ],
              ),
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
                            : 'عرض دليل الطلاب المسجلين',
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
                        subtitle: 'الفردية والجماعية على المنصة',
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
                        subtitle: 'تتطلب اعتماد أو رفض المراجع',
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
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final isSplit = constraints.maxWidth >= 880 &&
                    summary.academicStatus != null;

                final progressCard = _SubmissionProgressCard(
                  total: totalSubs,
                  reviewed: reviewedSubs,
                  pending: pendingSubs,
                  reviewedRatio: reviewedRatio,
                );

                if (isSplit) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: progressCard),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 7,
                        child: _AcademicStatusCard(
                          status: summary.academicStatus!,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    progressCard,
                    if (summary.academicStatus != null) ...[
                      const SizedBox(height: 16),
                      _AcademicStatusCard(status: summary.academicStatus!),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Text('سير العمل اليومي', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 980
                    ? 4
                    : constraints.maxWidth >= 600
                        ? 2
                        : 1;
                const spacing = 14.0;
                final tileWidth =
                    (constraints.maxWidth - (columns - 1) * spacing) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: tileWidth,
                      child: _QuickWorkflowTile(
                        title: 'مراجعة التسليمات المعلّقة',
                        subtitle: 'اعتماد الدرجات وإرسال الملاحظات',
                        icon: Icons.assignment_turned_in_rounded,
                        badgeColor: AppColors.warning,
                        badgeBg: AppColors.warningBg,
                        onTap: () => context.go(
                          '${AppRoutes.submissions}?status=PENDING',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _QuickWorkflowTile(
                        title: 'الشركات والتقييم المهني',
                        subtitle: 'متابعة مراحل العمل والتقييم المستقل',
                        icon: Icons.business_rounded,
                        badgeColor: AppColors.primary,
                        badgeBg: AppColors.infoBg,
                        onTap: () => context.go(AppRoutes.companies),
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _QuickWorkflowTile(
                        title: 'إشراف المجتمع',
                        subtitle: 'مراجعة المنشورات وقرارات الذكاء الآلي',
                        icon: Icons.forum_rounded,
                        badgeColor: AppColors.info,
                        badgeBg: AppColors.infoBg,
                        onTap: () => context.go(AppRoutes.community),
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _QuickWorkflowTile(
                        title: 'تذاكر الطلاب',
                        subtitle: 'متابعة تذاكر الدعم وتحديث حالتها',
                        icon: Icons.support_agent_rounded,
                        badgeColor: AppColors.success,
                        badgeBg: AppColors.successBg,
                        onTap: () => context.go(AppRoutes.tickets),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionProgressCard extends StatelessWidget {
  const _SubmissionProgressCard({
    required this.total,
    required this.reviewed,
    required this.pending,
    required this.reviewedRatio,
  });

  final int total;
  final int reviewed;
  final int pending;
  final double reviewedRatio;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final pct = (reviewedRatio * 100).round();

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.pie_chart_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'مؤشر إنجاز مراجعة التسليمات',
                  style: textTheme.titleMedium,
                ),
              ),
              StatusBadge(
                code: 'APPROVED',
                customLabel: AppFormatters.formatPercent(pct),
                tone: pending == 0 ? StatusTone.success : StatusTone.info,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: reviewedRatio,
              minHeight: 10,
              backgroundColor: AppColors.warningBg,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.success),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _LegendStat(
                  color: AppColors.success,
                  label: 'تمت مراجعتها',
                  value: AppFormatters.formatNumber(reviewed),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LegendStat(
                  color: AppColors.warning,
                  label: 'بانتظار المراجعة',
                  value: AppFormatters.formatNumber(pending),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LegendStat(
                  color: AppColors.primary,
                  label: 'الإجمالي',
                  value: AppFormatters.formatNumber(total),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendStat extends StatelessWidget {
  const _LegendStat({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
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

class _QuickWorkflowTile extends StatelessWidget {
  const _QuickWorkflowTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badgeColor,
    required this.badgeBg,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color badgeColor;
  final Color badgeBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: badgeColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 14,
            color: AppColors.textSecondary,
          ),
        ],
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

    return SurfaceCard(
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
                label: 'سجلات المزامنة',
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
