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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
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
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: AppColors.infoBg,
                        shape: BoxShape.circle,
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
                          const SizedBox(height: 4),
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
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _InfoItem(label: 'الكلية', value: student.college),
                    _InfoItem(label: 'التخصص', value: student.specialty),
                    _InfoItem(
                      label: 'النقاط',
                      value: AppFormatters.formatNumber(student.points),
                    ),
                    _InfoItem(
                      label: 'تاريخ التسجيل',
                      value: AppFormatters.formatDate(student.createdAt),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('المهارات', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          if (student.skills.isEmpty && student.extraSkills.isEmpty)
            const EmptyView(title: 'لا توجد مهارات مسجلة')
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
                      side: BorderSide(color: AppColors.border),
                      label: Text(skill, style: textTheme.bodySmall),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 24),
          Text('التسليمات الفردية الأخيرة', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          if (student.soloSubmissions.isEmpty)
            const EmptyView(title: 'لا توجد تسليمات فردية مسجلة')
          else
            ...student.soloSubmissions.map(
              (sub) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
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
                                style: textTheme.bodySmall,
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
          const SizedBox(height: 24),
          Text('المشاريع المنجزة على المنصة', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          if (student.platformProjects.isEmpty)
            const EmptyView(title: 'لا توجد مشاريع منجزة بعد')
          else
            ...student.platformProjects.map(
              (proj) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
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

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Text(
      '$label: ${value.isEmpty ? "—" : value}',
      style: textTheme.bodyMedium,
    );
  }
}
