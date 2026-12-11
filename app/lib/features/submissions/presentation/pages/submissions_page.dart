import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/submission.dart';
import '../providers/submissions_providers.dart';

class SubmissionsPage extends ConsumerStatefulWidget {
  const SubmissionsPage({super.key, this.initialStatus});

  final String? initialStatus;

  @override
  ConsumerState<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends ConsumerState<SubmissionsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  SubmissionItem? _selected;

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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SubmissionItem> _filterItems(List<SubmissionItem> items) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((item) {
      return item.projectTitle.toLowerCase().contains(q) ||
          item.submitterName.toLowerCase().contains(q) ||
          item.submitterEmail.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(submissionsFilterProvider);
    final submissionsAsync = ref.watch(submissionsListProvider);
    final isWideWorkspace = MediaQuery.sizeOf(context).width >= 980;
    final totalMatched = submissionsAsync.maybeWhen(
      data: (raw) => _filterItems(raw).length,
      orElse: () => null,
    );

    return AppScaffold(
      title: 'التسليمات والمراجعة',
      subtitle: 'مراجعة أعمال الطلاب الفردية والجماعية واعتمادها',
      currentRoute: AppRoutes.submissions,
      actions: [
        IconButton(
          onPressed: () {
            setState(() => _selected = null);
            ref.invalidate(submissionsListProvider);
          },
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageToolbar(
            title: 'قائمة التسليمات',
            countLabel: totalMatched == null
                ? null
                : 'النتائج: ${AppFormatters.formatNumber(totalMatched)}',
            bottom: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _ChoiceChipGroup(
                      label: 'النوع:',
                      options: const [
                        ('solo', 'فردي'),
                        ('team', 'جماعي'),
                      ],
                      selected: filter.type,
                      onSelected: (type) {
                        setState(() => _selected = null);
                        ref.read(submissionsFilterProvider.notifier).state =
                            filter.copyWith(type: type);
                      },
                    ),
                    _ChoiceChipGroup(
                      label: 'الحالة:',
                      options: const [
                        ('PENDING', 'بانتظار المراجعة'),
                        ('APPROVED', 'مقبول'),
                        ('REJECTED', 'مرفوض'),
                      ],
                      selected: filter.status,
                      onSelected: (status) {
                        setState(() => _selected = null);
                        ref.read(submissionsFilterProvider.notifier).state =
                            filter.copyWith(status: status);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  decoration: const InputDecoration(
                    hintText: 'ابحث باسم الطالب أو البريد أو عنوان المشروع...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ],
            ),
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
              data: (rawItems) {
                final items = _filterItems(rawItems);
                if (items.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد تسليمات مطابقة للتصفية الحالية',
                    icon: Icons.assignment_turned_in_rounded,
                  );
                }

                if (!isWideWorkspace) {
                  return _SubmissionsList(
                    items: items,
                    selectedId: null,
                    onTapItem: (item) => showDialog<void>(
                      context: context,
                      builder: (_) => Dialog(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 580),
                          child: _SubmissionDetailPanel(
                            item: item,
                            isDialog: true,
                            onReviewed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final activeSelection = _selected != null &&
                        items.any((e) => e.id == _selected!.id)
                    ? items.firstWhere((e) => e.id == _selected!.id)
                    : items.first;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _SubmissionsList(
                        items: items,
                        selectedId: activeSelection.id,
                        onTapItem: (item) => setState(() => _selected = item),
                      ),
                    ),
                    VerticalDivider(width: 1, color: AppColors.border),
                    Expanded(
                      flex: 6,
                      child: Container(
                        color: AppColors.background,
                        child: _SubmissionDetailPanel(
                          key: ValueKey(
                            '${activeSelection.id}_${activeSelection.status}',
                          ),
                          item: activeSelection,
                          isDialog: false,
                          onReviewed: () => setState(() => _selected = null),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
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
    required this.selectedId,
    required this.onTapItem,
  });

  final List<SubmissionItem> items;
  final String? selectedId;
  final void Function(SubmissionItem) onTapItem;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = selectedId == item.id;

        return SurfaceCard(
          isSelected: isSelected,
          padding: const EdgeInsets.all(16),
          onTap: () => onTapItem(item),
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
                      style: textTheme.titleMedium?.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(code: item.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.submitterName,
                      style: textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppFormatters.formatDate(item.createdAt),
                    style: textTheme.bodySmall,
                  ),
                  if (item.grade != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.infoBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'الدرجة: ${AppFormatters.formatNumber(item.grade!)}/١٠٠',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SubmissionDetailPanel extends ConsumerStatefulWidget {
  const _SubmissionDetailPanel({
    super.key,
    required this.item,
    required this.isDialog,
    required this.onReviewed,
  });

  final SubmissionItem item;
  final bool isDialog;
  final VoidCallback onReviewed;

  @override
  ConsumerState<_SubmissionDetailPanel> createState() =>
      _SubmissionDetailPanelState();
}

class _SubmissionDetailPanelState
    extends ConsumerState<_SubmissionDetailPanel> {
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
      widget.onReviewed();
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تفاصيل التسليم والمراجعة',
                          style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        item.projectTitle.isEmpty
                            ? item.id
                            : item.projectTitle,
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(code: item.status),
              ],
            ),
            const SizedBox(height: 16),
            SurfaceCard(
              backgroundColor: AppColors.background,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DetailFieldRow(
                    icon: Icons.layers_rounded,
                    label: 'النوع',
                    value: AppFormatters.projectTypeLabel(item.type),
                  ),
                  DetailFieldRow(
                    icon: Icons.person_rounded,
                    label: 'المُسلِّم',
                    value: item.submitterName,
                  ),
                  if (item.submitterEmail.isNotEmpty)
                    DetailFieldRow(
                      icon: Icons.email_rounded,
                      label: 'البريد الإلكتروني',
                      value: item.submitterEmail,
                    ),
                  if (item.teamMembers.isNotEmpty)
                    DetailFieldRow(
                      icon: Icons.groups_rounded,
                      label: 'أعضاء الفريق',
                      value: item.teamMembers.join('، '),
                    ),
                  if (item.url != null && item.url!.isNotEmpty)
                    DetailFieldRow(
                      icon: Icons.link_rounded,
                      label: 'الرابط المرفق',
                      value: item.url!,
                      trailing: IconButton(
                        tooltip: 'نسخ الرابط',
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: item.url!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم نسخ رابط التسليم'),
                            ),
                          );
                        },
                      ),
                    ),
                  if (item.notes != null && item.notes!.isNotEmpty)
                    DetailFieldRow(
                      icon: Icons.notes_rounded,
                      label: 'ملاحظات الطالب',
                      value: item.notes!,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (item.studentId != null && item.studentId!.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () {
                      if (widget.isDialog) Navigator.of(context).pop();
                      context.push(AppRoutes.studentDetails(item.studentId!));
                    },
                    icon: const Icon(Icons.person_search_rounded, size: 18),
                    label: const Text('فتح ملف الطالب'),
                  ),
                OutlinedButton.icon(
                  onPressed: () {
                    if (widget.isDialog) Navigator.of(context).pop();
                    context.go(
                      '${AppRoutes.securityReview}?submissionId=${item.id}',
                    );
                  },
                  icon: const Icon(Icons.verified_user_rounded, size: 18),
                  label: const Text('الفحص الأمني للتسليم'),
                ),
              ],
            ),
            const Divider(height: 28),
            if (!item.isPending) ...[
              SurfaceCard(
                backgroundColor: AppColors.surfaceMint,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تمت مراجعة هذا التسليم مسبقاً ولا يمكن تعديله.',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.grade != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        'الدرجة المعتمدة: ${AppFormatters.formatNumber(item.grade!)} / ١٠٠',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                        ),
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
              SurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('قرار المراجعة', style: textTheme.titleMedium),
                    const SizedBox(height: 12),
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
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final score in const [75, 85, 95, 100])
                            ActionChip(
                              label: Text(AppFormatters.formatNumber(score)),
                              backgroundColor: AppColors.surfaceBlue,
                              onPressed: isSubmitting
                                  ? null
                                  : () => _gradeController.text = '$score',
                            ),
                        ],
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
                  ],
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
                if (widget.isDialog)
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('إغلاق'),
                  ),
                if (item.isPending) ...[
                  if (widget.isDialog) const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: isSubmitting ? null : _save,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.background,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: const Text('حفظ المراجعة'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
