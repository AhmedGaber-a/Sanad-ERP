import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../domain/entities/student.dart';
import '../providers/students_providers.dart';

class StudentDetailPage extends ConsumerWidget {
  const StudentDetailPage({
    super.key,
    required this.studentId,
  });

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(studentDetailProvider(studentId));

    return AppScaffold(
      title: 'ملف الطالب',
      subtitle: 'بيانات الطالب وسجل التسليمات والمشاريع (للقراءة فقط)',
      currentRoute: AppRoutes.students,
      actions: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_forward_rounded),
          tooltip: 'رجوع',
        ),
      ],
      body: detailAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message:
              error is Failure ? error.message : 'تعذر تحميل بيانات الطالب',
          onRetry: () => ref.invalidate(studentDetailProvider(studentId)),
        ),
        data: (student) => _StudentDetailBody(student: student),
      ),
    );
  }
}

class _StudentDetailBody extends StatelessWidget {
  const _StudentDetailBody({required this.student});

  final StudentDetail student;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayName =
        student.fullName.isNotEmpty ? student.fullName : student.name;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SurfaceCard(
            backgroundColor: AppColors.surfaceBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(displayName, style: textTheme.titleLarge),
                          const SizedBox(height: 3),
                          Text(student.email, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                    StatusBadge(
                      code: student.isVerified ? 'APPROVED' : 'PENDING',
                      customLabel:
                          student.isVerified ? 'حساب موثق' : 'غير موثق',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    _InfoPill(label: 'الكلية', value: student.college),
                    _InfoPill(label: 'التخصص', value: student.specialty),
                    _InfoPill(
                      label: 'النقاط',
                      value: AppFormatters.formatNumber(student.points),
                    ),
                    _InfoPill(
                      label: 'تاريخ التسجيل',
                      value: AppFormatters.formatDate(student.createdAt),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المهارات', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                if (student.skills.isEmpty && student.extraSkills.isEmpty)
                  Text('لا توجد مهارات مسجلة', style: textTheme.bodySmall)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...student.skills,
                      ...student.extraSkills,
                    ]
                        .map(
                          (skill) => Chip(
                            backgroundColor: AppColors.surfaceMint,
                            label: Text(skill, style: textTheme.bodySmall),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('التسليمات الفردية الأخيرة', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          if (student.soloSubmissions.isEmpty)
            const EmptyView(title: 'لا توجد تسليمات فردية مسجلة')
          else
            ...student.soloSubmissions.map(
              (sub) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub.projectTitle.isNotEmpty
                                  ? sub.projectTitle
                                  : sub.name,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'التاريخ: ${AppFormatters.formatDate(sub.createdAt)}',
                              style: textTheme.bodySmall,
                            ),
                            if (sub.grade != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'التقييم العملي: ${AppFormatters.formatNumber(sub.grade!)}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      StatusBadge(code: sub.status),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text('المشاريع المنجزة على المنصة', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          if (student.platformProjects.isEmpty)
            const EmptyView(title: 'لا توجد مشاريع منجزة بعد')
          else
            ...student.platformProjects.map(
              (proj) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  backgroundColor: AppColors.surfaceMint,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(proj.title, style: textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'المجال: ${proj.domain}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (proj.status.isNotEmpty)
                        StatusBadge(code: proj.status),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? '—' : value,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
