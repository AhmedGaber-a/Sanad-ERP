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
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/student.dart';
import '../providers/students_providers.dart';

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});

  @override
  ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch() {
    ref.read(studentsQueryProvider.notifier).state = StudentsQuery(
      search: _searchController.text.trim(),
      page: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(studentsQueryProvider);
    final studentsAsync = ref.watch(studentsListProvider);
    final totalCount = studentsAsync.maybeWhen(
      data: (d) => d.total,
      orElse: () => null,
    );

    return AppScaffold(
      title: 'الطلاب',
      subtitle: 'دليل الطلاب المسجلين وملفاتهم العملية (للقراءة فقط)',
      currentRoute: AppRoutes.students,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(studentsListProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        children: [
          PageToolbar(
            title: 'قائمة الطلاب',
            countLabel: totalCount == null
                ? null
                : 'الإجمالي: ${AppFormatters.formatNumber(totalCount)}',
            bottom: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _applySearch(),
                    decoration: const InputDecoration(
                      hintText: 'ابحث بالاسم أو البريد الإلكتروني...',
                      prefixIcon: Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _applySearch,
                  child: const Text('بحث'),
                ),
              ],
            ),
          ),
          Expanded(
            child: studentsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) {
                final message = error is Failure
                    ? error.message
                    : 'تعذر تحميل قائمة الطلاب';
                return ErrorView(
                  message: message,
                  isInDevelopment: error is FeatureNotAvailableFailure ||
                      message == AppConstants.inDevelopmentMessage,
                  onRetry: () => ref.invalidate(studentsListProvider),
                );
              },
              data: (data) {
                if (data.items.isEmpty) {
                  return const EmptyView(
                    title: 'لا يوجد طلاب مطابقون للبحث',
                    icon: Icons.groups_rounded,
                  );
                }
                return _StudentsListBody(
                  data: data,
                  currentPage: query.page,
                  onPageChanged: (newPage) {
                    ref.read(studentsQueryProvider.notifier).state =
                        StudentsQuery(
                      search: query.search,
                      page: newPage,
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

class _StudentsListBody extends StatelessWidget {
  const _StudentsListBody({
    required this.data,
    required this.currentPage,
    required this.onPageChanged,
  });

  final PaginatedStudents data;
  final int currentPage;
  final void Function(int) onPageChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totalPages = (data.total / data.limit).ceil().clamp(1, 999999);

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 2 : 1;
              if (columns == 1) {
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: data.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _StudentCard(student: data.items[index]),
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final student in data.items)
                      SizedBox(
                        width: (constraints.maxWidth - 48 - 16) / 2,
                        child: _StudentCard(student: student),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: currentPage > 1
                    ? () => onPageChanged(currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                label: const Text('السابق'),
              ),
              Text(
                'صفحة ${AppFormatters.formatNumber(currentPage)} من ${AppFormatters.formatNumber(totalPages)}',
                style: textTheme.bodyMedium,
              ),
              OutlinedButton.icon(
                onPressed: currentPage < totalPages
                    ? () => onPageChanged(currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 18),
                label: const Text('التالي'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.student});

  final StudentSummary student;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      onTap: () => context.push(AppRoutes.studentDetails(student.id)),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.infoBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName.isEmpty ? 'طالب بدون اسم' : student.fullName,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  student.email,
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (student.college.isNotEmpty)
                      StatusBadge(
                        code: 'INFO',
                        customLabel: student.college,
                        tone: StatusTone.info,
                      ),
                    if (student.academicYear != null)
                      StatusBadge(
                        code: 'YEAR',
                        customLabel:
                            'الفرقة ${AppFormatters.formatNumber(student.academicYear!)}',
                        tone: StatusTone.success,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 15,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
