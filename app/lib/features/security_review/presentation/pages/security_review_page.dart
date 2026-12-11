import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../submissions/domain/entities/submission.dart';
import '../../../submissions/presentation/providers/submissions_providers.dart';
import '../providers/security_review_providers.dart';

class SecurityReviewPage extends ConsumerStatefulWidget {
  const SecurityReviewPage({super.key, this.initialSubmissionId});

  final String? initialSubmissionId;

  @override
  ConsumerState<SecurityReviewPage> createState() => _SecurityReviewPageState();
}

class _SecurityReviewPageState extends ConsumerState<SecurityReviewPage> {
  final _filterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final id = widget.initialSubmissionId?.trim() ?? '';
    if (id.isNotEmpty) {
      _filterController.text = id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(securityFilterSubmissionIdProvider.notifier).state = id;
      });
    }
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(securityReviewsListProvider);
    final submissions =
        ref.watch(submissionsDirectoryProvider).valueOrNull ?? const [];
    final submissionsById = <String, SubmissionItem>{
      for (final s in submissions) s.id: s,
    };
    final selectedSubmissionId = ref.watch(securityFilterSubmissionIdProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'الفحص الأمني اليدوي',
      subtitle: 'فحص استرشادي لكل تسليم دون حجب تلقائي',
      currentRoute: AppRoutes.securityReview,
      actions: [
        IconButton(
          onPressed: () {
            ref.invalidate(securityReviewsListProvider);
            ref.invalidate(submissionsDirectoryProvider);
          },
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _CreateSecurityReviewDialog(
            initialSubmissionId: selectedSubmissionId,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.verified_user_rounded),
        label: const Text('تسجيل فحص أمني'),
      ),
      body: Column(
        children: [
          PageToolbar(
            title: 'سجل الفحوصات الأمنية',
            subtitle:
                'ملاحظات أمان استرشادية (مجتاز أو توجد ملاحظة) دون حظر تلقائي للتسليم',
            countLabel: reviewsAsync.maybeWhen(
              data: (items) =>
                  'الإجمالي: ${AppFormatters.formatNumber(items.length)}',
              orElse: () => null,
            ),
            trailing: ElevatedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _CreateSecurityReviewDialog(
                  initialSubmissionId: selectedSubmissionId,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('تسجيل فحص'),
            ),
            bottom: submissions.isNotEmpty
                ? DropdownButtonFormField<String>(
                    initialValue: selectedSubmissionId.isEmpty
                        ? ''
                        : (submissionsById.containsKey(selectedSubmissionId)
                            ? selectedSubmissionId
                            : ''),
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'تصفية حسب التسليم',
                      prefixIcon: Icon(Icons.filter_alt_rounded),
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('كل التسليمات'),
                      ),
                      ...submissions.map(
                        (s) => DropdownMenuItem<String>(
                          value: s.id,
                          child: Text(
                            '${s.projectTitle} — ${s.submitterName} (${AppFormatters.projectTypeLabel(s.type)})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      ref
                          .read(securityFilterSubmissionIdProvider.notifier)
                          .state = v ?? '';
                    },
                  )
                : Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _filterController,
                          decoration: const InputDecoration(
                            hintText: 'تصفية بمعرّف التسليم (اختياري)...',
                            prefixIcon: Icon(Icons.search_rounded),
                            isDense: true,
                          ),
                          onSubmitted: (v) {
                            ref
                                .read(
                                  securityFilterSubmissionIdProvider.notifier,
                                )
                                .state = v.trim();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(securityFilterSubmissionIdProvider.notifier)
                              .state = _filterController.text.trim();
                        },
                        child: const Text('تطبيق'),
                      ),
                    ],
                  ),
          ),
          Expanded(
            child: reviewsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : 'تعذر تحميل الفحوصات الأمنية',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(securityReviewsListProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    title: 'لا توجد فحوصات أمنية مسجلة',
                    icon: Icons.verified_user_rounded,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final r = items[index];
                    final sub = submissionsById[r.submissionId];
                    final heading = sub != null
                        ? '${sub.projectTitle} — ${sub.submitterName}'
                        : 'التسليم: ${r.submissionId}';
                    return SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: r.result == 'PASSED'
                                      ? AppColors.successBg
                                      : AppColors.errorBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  r.result == 'PASSED'
                                      ? Icons.verified_rounded
                                      : Icons.warning_rounded,
                                  color: r.result == 'PASSED'
                                      ? AppColors.success
                                      : AppColors.error,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  heading,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(code: r.result),
                            ],
                          ),
                          if (r.notes != null && r.notes!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'الملاحظات: ${r.notes}',
                                style: textTheme.bodyMedium,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            '${(r.reviewedBy != null && r.reviewedBy!.isNotEmpty) ? "بواسطة: ${r.reviewedBy} • " : ""}التاريخ: ${AppFormatters.formatDateTime(r.createdAt)}',
                            style: textTheme.bodySmall,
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

class _CreateSecurityReviewDialog extends ConsumerStatefulWidget {
  const _CreateSecurityReviewDialog({this.initialSubmissionId = ''});

  final String initialSubmissionId;

  @override
  ConsumerState<_CreateSecurityReviewDialog> createState() =>
      _CreateSecurityReviewDialogState();
}

class _CreateSecurityReviewDialogState
    extends ConsumerState<_CreateSecurityReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _submissionIdController;
  final _notesController = TextEditingController();
  String? _selectedSubmissionId;
  bool _useManualId = false;
  String _result = 'PASSED';
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSubmissionId.trim();
    _submissionIdController = TextEditingController(text: initial);
    if (initial.isNotEmpty) {
      _selectedSubmissionId = initial;
    }
  }

  @override
  void dispose() {
    _submissionIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final submissionId = (!_useManualId && _selectedSubmissionId != null)
        ? _selectedSubmissionId!
        : _submissionIdController.text;
    final (ok, msg) = await ref.read(securityReviewActionsProvider).submit(
          submissionId: submissionId,
          result: _result,
          notes: _notesController.text,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } else {
      setState(() => _error = msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(securityReviewSubmittingProvider);
    final submissions =
        ref.watch(submissionsDirectoryProvider).valueOrNull ?? const [];

    return AlertDialog(
      title: const Text('تسجيل فحص أمني'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (submissions.isNotEmpty && !_useManualId)
              DropdownButtonFormField<String>(
                initialValue: (_selectedSubmissionId != null &&
                        submissions.any((s) => s.id == _selectedSubmissionId))
                    ? _selectedSubmissionId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'التسليم *'),
                items: submissions
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s.id,
                        child: Text(
                          '${s.projectTitle} — ${s.submitterName} (${AppFormatters.projectTypeLabel(s.type)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'يرجى اختيار التسليم' : null,
                onChanged: isBusy
                    ? null
                    : (v) => setState(() => _selectedSubmissionId = v),
              )
            else
              TextFormField(
                controller: _submissionIdController,
                enabled: !isBusy,
                validator: (v) =>
                    AppValidators.validateRequired(v, label: 'معرّف التسليم'),
                decoration: const InputDecoration(labelText: 'معرّف التسليم *'),
              ),
            if (submissions.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: isBusy
                      ? null
                      : () => setState(() => _useManualId = !_useManualId),
                  child: Text(
                    _useManualId
                        ? 'الاختيار من قائمة التسليمات'
                        : 'إدخال المعرّف يدوياً',
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('مجتاز'),
                  selected: _result == 'PASSED',
                  selectedColor: AppColors.successBg,
                  onSelected: (_) => setState(() => _result = 'PASSED'),
                ),
                ChoiceChip(
                  label: const Text('توجد ملاحظة أمنية'),
                  selected: _result == 'ISSUE',
                  selectedColor: AppColors.errorBg,
                  onSelected: (_) => setState(() => _result = 'ISSUE'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              enabled: !isBusy,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظات الفحص (اختياري)',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isBusy ? null : () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: isBusy ? null : _submit,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
