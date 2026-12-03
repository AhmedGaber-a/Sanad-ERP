import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/submission.dart';
import '../providers/submissions_providers.dart';

class SubmissionsPage extends ConsumerStatefulWidget {
  const SubmissionsPage({super.key, this.initialStatus});

  final String? initialStatus;

  @override
  ConsumerState<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends ConsumerState<SubmissionsPage> {
  @override
  void initState() {
    super.initState();
    final initial = widget.initialStatus?.toUpperCase();
    if (initial == 'PENDING' ||
        initial == 'APPROVED' ||
        initial == 'REJECTED') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final current = ref.read(submissionsFilterProvider);
        if (current.status != initial) {
          ref.read(submissionsFilterProvider.notifier).state =
              current.copyWith(status: initial);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(submissionsFilterProvider);
    final submissionsAsync = ref.watch(submissionsListProvider);

    return AppScaffold(
      title: 'التسليمات',
      currentRoute: AppRoutes.submissions,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(submissionsListProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FilterBar(
            filter: filter,
            onChanged: (next) {
              ref.read(submissionsFilterProvider.notifier).state = next;
            },
          ),
          Expanded(
            child: submissionsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : 'تعذر تحميل قائمة التسليمات',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(submissionsListProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد تسليمات مطابقة للتصفية الحالية',
                    icon: Icons.assignment_turned_in_rounded,
                  );
                }
                return _SubmissionsList(
                  items: items,
                  onTapItem: (item) => _openDetailsDialog(context, item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDetailsDialog(
    BuildContext context,
    SubmissionItem item,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _SubmissionReviewDialog(item: item),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filter,
    required this.onChanged,
  });

  final SubmissionsFilter filter;
  final void Function(SubmissionsFilter) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _ChoiceChipGroup(
            label: 'النوع:',
            options: const [
              ('solo', 'فردي'),
              ('team', 'جماعي'),
            ],
            selected: filter.type,
            onSelected: (type) => onChanged(filter.copyWith(type: type)),
          ),
          _ChoiceChipGroup(
            label: 'الحالة:',
            options: const [
              ('PENDING', 'بانتظار المراجعة'),
              ('APPROVED', 'مقبول'),
              ('REJECTED', 'مرفوض'),
            ],
            selected: filter.status,
            onSelected: (status) => onChanged(filter.copyWith(status: status)),
          ),
        ],
      ),
    );
  }
}

class _ChoiceChipGroup extends StatelessWidget {
  const _ChoiceChipGroup({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<(String, String)> options;
  final String selected;
  final void Function(String) onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label, style: textTheme.labelLarge),
        for (final (value, title) in options)
          ChoiceChip(
            label: Text(title),
            selected: selected == value,
            selectedColor: AppColors.surfaceBlue,
            backgroundColor: AppColors.background,
            side: BorderSide(
              color: selected == value ? AppColors.primary : AppColors.border,
            ),
            labelStyle: textTheme.bodySmall?.copyWith(
              color: selected == value
                  ? AppColors.primary
                  : AppColors.textPrimary,
              fontWeight:
                  selected == value ? FontWeight.w700 : FontWeight.w500,
            ),
            onSelected: (_) => onSelected(value),
          ),
      ],
    );
  }
}

class _SubmissionsList extends StatelessWidget {
  const _SubmissionsList({
    required this.items,
    required this.onTapItem,
  });

  final List<SubmissionItem> items;
  final void Function(SubmissionItem) onTapItem;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    if (isWide) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: DataTable(
            headingRowColor:
                WidgetStateProperty.all(AppColors.surfaceBlue),
            columns: const [
              DataColumn(label: Text('الطالب / الفريق')),
              DataColumn(label: Text('المشروع')),
              DataColumn(label: Text('التاريخ')),
              DataColumn(label: Text('الحالة')),
              DataColumn(label: Text('التقييم')),
            ],
            rows: items.map((item) {
              return DataRow(
                onSelectChanged: (_) => onTapItem(item),
                cells: [
                  DataCell(Text(item.submitterName)),
                  DataCell(Text(item.projectTitle)),
                  DataCell(Text(AppFormatters.formatDate(item.createdAt))),
                  DataCell(StatusBadge(code: item.status)),
                  DataCell(
                    Text(
                      item.grade != null
                          ? AppFormatters.formatNumber(item.grade!)
                          : '—',
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return Material(
          color: AppColors.surfaceBlue,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onTapItem(item),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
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
                          item.projectTitle.isEmpty
                              ? 'مشروع عملي'
                              : item.projectTitle,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      StatusBadge(code: item.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'المُسلِّم: ${item.submitterName}',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تاريخ التسليم: ${AppFormatters.formatDate(item.createdAt)}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubmissionReviewDialog extends ConsumerStatefulWidget {
  const _SubmissionReviewDialog({required this.item});

  final SubmissionItem item;

  @override
  ConsumerState<_SubmissionReviewDialog> createState() =>
      _SubmissionReviewDialogState();
}

class _SubmissionReviewDialogState
    extends ConsumerState<_SubmissionReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  final _gradeController = TextEditingController();
  final _feedbackController = TextEditingController();
  String _action = 'approve';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.item.grade != null) {
      _gradeController.text = widget.item.grade.toString();
    }
    if (widget.item.feedback != null) {
      _feedbackController.text = widget.item.feedback!;
    }
  }

  @override
  void dispose() {
    _gradeController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!widget.item.isPending) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final int? grade = _action == 'approve'
        ? int.tryParse(_gradeController.text.trim())
        : null;

    setState(() => _errorMessage = null);

    final (ok, error) = await ref
        .read(submissionReviewControllerProvider)
        .submitReview(
          type: widget.item.type,
          id: widget.item.id,
          action: _action,
          grade: grade,
          feedback: _feedbackController.text,
        );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ نتيجة المراجعة بنجاح')),
      );
    } else {
      setState(() => _errorMessage = error ?? 'تعذر حفظ المراجعة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;
    final isSubmitting = ref.watch(submissionReviewSubmittingProvider);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تفاصيل التسليم',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    StatusBadge(code: item.status),
                  ],
                ),
                const SizedBox(height: 16),
                _DetailLine(label: 'المشروع', value: item.projectTitle),
                _DetailLine(
                  label: 'النوع',
                  value: AppFormatters.projectTypeLabel(item.type),
                ),
                _DetailLine(label: 'المُسلِّم', value: item.submitterName),
                if (item.submitterEmail.isNotEmpty)
                  _DetailLine(
                    label: 'البريد الإلكتروني',
                    value: item.submitterEmail,
                  ),
                if (item.teamMembers.isNotEmpty)
                  _DetailLine(
                    label: 'أعضاء الفريق',
                    value: item.teamMembers.join('، '),
                  ),
                if (item.url != null && item.url!.isNotEmpty)
                  _DetailLine(label: 'الرابط المرفق', value: item.url!),
                if (item.notes != null && item.notes!.isNotEmpty)
                  _DetailLine(label: 'ملاحظات الطالب', value: item.notes!),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (item.studentId != null && item.studentId!.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.push(
                            AppRoutes.studentDetails(item.studentId!),
                          );
                        },
                        icon: const Icon(Icons.person_search_rounded, size: 18),
                        label: const Text('ملف الطالب'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.go(
                          '${AppRoutes.securityReview}?submissionId=${item.id}',
                        );
                      },
                      icon: const Icon(Icons.verified_user_rounded, size: 18),
                      label: const Text('الفحص الأمني'),
                    ),
                  ],
                ),
                const Divider(height: 28),
                if (!item.isPending) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تمت مراجعة هذا التسليم مسبقاً ولا يمكن تعديله.',
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (item.grade != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'الدرجة المعتمدة: ${AppFormatters.formatNumber(item.grade!)} / ١٠٠',
                          ),
                        ],
                        if (item.feedback != null &&
                            item.feedback!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text('الملاحظات: ${item.feedback}'),
                        ],
                        if (item.reviewedBy != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'المراجع: ${item.reviewedBy} (${AppFormatters.formatDateTime(item.reviewedAt)})',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ] else ...[
                  Text('قرار المراجعة', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: [
                      ChoiceChip(
                        label: const Text('قبول'),
                        selected: _action == 'approve',
                        selectedColor: AppColors.successBg,
                        onSelected: isSubmitting
                            ? null
                            : (_) => setState(() => _action = 'approve'),
                      ),
                      ChoiceChip(
                        label: const Text('رفض'),
                        selected: _action == 'reject',
                        selectedColor: AppColors.errorBg,
                        onSelected: isSubmitting
                            ? null
                            : (_) => setState(() => _action = 'reject'),
                      ),
                    ],
                  ),
                  if (_action == 'approve') ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _gradeController,
                      enabled: !isSubmitting,
                      keyboardType: TextInputType.number,
                      validator: AppValidators.validateScore,
                      decoration: const InputDecoration(
                        labelText: 'الدرجة العملية (٠ - ١٠٠) *',
                        hintText: 'مثال: 85',
                        prefixIcon: Icon(Icons.grade_rounded),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _feedbackController,
                    enabled: !isSubmitting,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات المراجع',
                      hintText: 'أضف ملاحظاتك حول التسليم...',
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('إغلاق'),
                    ),
                    if (item.isPending) ...[
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: isSubmitting ? null : _save,
                        child: isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.background,
                                ),
                              )
                            : const Text('حفظ المراجعة'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value.isEmpty ? '—' : value),
          ],
        ),
      ),
    );
  }
}
