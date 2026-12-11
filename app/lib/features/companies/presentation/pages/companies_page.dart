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
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/providers/students_providers.dart';
import '../../domain/entities/company_models.dart';
import '../providers/companies_providers.dart';

class CompaniesPage extends ConsumerWidget {
  const CompaniesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companiesCount = ref.watch(companiesListProvider).valueOrNull?.length;
    final casesCount = ref.watch(companyCasesListProvider).valueOrNull?.length;
    final evalsCount =
        ref.watch(professionalEvaluationsProvider).valueOrNull?.length;

    String tabTitle(String base, int? count) => count == null
        ? base
        : '$base (${AppFormatters.formatNumber(count)})';

    return DefaultTabController(
      length: 3,
      child: AppScaffold(
        title: 'الشركات الشريكة والتقييم المهني',
        subtitle: 'إدارة الشراكات ومسار الحالات من الاستلام حتى النشر المستقل',
        currentRoute: AppRoutes.companies,
        actions: [
          IconButton(
            onPressed: () {
              ref.invalidate(companiesListProvider);
              ref.invalidate(companyCasesListProvider);
              ref.invalidate(professionalEvaluationsProvider);
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث',
          ),
        ],
        body: Column(
          children: [
            Container(
              color: AppColors.background,
              child: TabBar(
                tabs: [
                  Tab(text: tabTitle('الشركات الشريكة', companiesCount)),
                  Tab(text: tabTitle('حالات الشركات', casesCount)),
                  Tab(text: tabTitle('التقييم المهني', evalsCount)),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _CompaniesTab(),
                  _CasesTab(),
                  _ProfessionalEvaluationsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompaniesTab extends ConsumerWidget {
  const _CompaniesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companiesAsync = ref.watch(companiesListProvider);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        PageToolbar(
          title: 'دليل الشركات الشريكة',
          countLabel: companiesAsync.maybeWhen(
            data: (items) =>
                'الإجمالي: ${AppFormatters.formatNumber(items.length)}',
            orElse: () => null,
          ),
          trailing: ElevatedButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const _CreateCompanyDialog(),
            ),
            icon: const Icon(Icons.add_business_rounded, size: 18),
            label: const Text('إضافة شركة'),
          ),
        ),
        Expanded(
          child: companiesAsync.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              message: error is Failure
                  ? error.message
                  : 'تعذر تحميل الشركات الشريكة',
              isInDevelopment: error is FeatureNotAvailableFailure,
              onRetry: () => ref.invalidate(companiesListProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return EmptyView(
                  title: 'لا توجد شركات شريكة مسجلة بعد',
                  icon: Icons.business_rounded,
                  action: ElevatedButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const _CreateCompanyDialog(),
                    ),
                    icon: const Icon(Icons.add_business_rounded),
                    label: const Text('إضافة شركة شريكة'),
                  ),
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 900 ? 2 : 1;
                  Widget buildCompanyCard(PartnerCompany c) {
                    return SurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBlue,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.business_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text(
                                  c.contactEmail,
                                  style: textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) =>
                                  _CreateCaseDialog(initialCompanyId: c.id),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('حالة جديدة'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (columns == 1) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => buildCompanyCard(items[i]),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final c in items)
                          SizedBox(
                            width: (constraints.maxWidth - 48 - 16) / 2,
                            child: buildCompanyCard(c),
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
    );
  }
}

class _CasesTab extends ConsumerStatefulWidget {
  const _CasesTab();

  @override
  ConsumerState<_CasesTab> createState() => _CasesTabState();
}

class _CasesTabState extends ConsumerState<_CasesTab> {
  String _stateFilter = 'ALL';

  Future<void> _promptAndTransition(
    BuildContext context,
    CompanyCase item,
    String nextState,
  ) async {
    final noteController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('انتقال الحالة إلى: ${AppFormatters.statusLabel(nextState)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'سيتم نقل "${item.title}" من مرحلة ${AppFormatters.statusLabel(item.state)} إلى ${AppFormatters.statusLabel(nextState)}.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'ملاحظة الانتقال (اختياري)',
                hintText: 'مثال: تم فحص الملفات واعتماد التجربة',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('تأكيد الانتقال'),
          ),
        ],
      ),
    );
    final note = noteController.text.trim();
    noteController.dispose();
    if (confirmed != true || !context.mounted) return;

    final (_, msg) = await ref.read(companiesActionsProvider).transitionCase(
          caseId: item.id,
          toState: nextState,
          note: note.isEmpty ? null : note,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final casesAsync = ref.watch(companyCasesListProvider);
    final companies = ref.watch(companiesListProvider).valueOrNull ?? const [];
    final companyNamesById = <String, String>{
      for (final c in companies) c.id: c.name,
    };
    final isBusy = ref.watch(companiesActionBusyProvider);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        PageToolbar(
          title: 'مسار حالات الشركات',
          subtitle: 'المسار القياسي الإلزامي من الاستلام حتى النشر',
          trailing: ElevatedButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const _CreateCaseDialog(),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('حالة شركة جديدة'),
          ),
          bottom: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('كل المراحل'),
                  selected: _stateFilter == 'ALL',
                  onSelected: (_) => setState(() => _stateFilter = 'ALL'),
                ),
                for (final st in CompanyCase.workflowOrder) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(AppFormatters.statusLabel(st)),
                    selected: _stateFilter == st,
                    onSelected: (_) => setState(() => _stateFilter = st),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: casesAsync.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              message:
                  error is Failure ? error.message : 'تعذر تحميل حالات الشركات',
              isInDevelopment: error is FeatureNotAvailableFailure,
              onRetry: () => ref.invalidate(companyCasesListProvider),
            ),
            data: (rawCases) {
              final cases = _stateFilter == 'ALL'
                  ? rawCases
                  : rawCases
                      .where((c) => c.state.toUpperCase() == _stateFilter)
                      .toList();
              if (cases.isEmpty) {
                return const EmptyView(
                  title: 'لا توجد حالات شركات في هذه المرحلة',
                  icon: Icons.cases_rounded,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: cases.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = cases[index];
                  final next = item.nextState;
                  final stepIdx = CompanyCase.workflowOrder
                      .indexOf(item.state.toUpperCase());

                  return SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title, style: textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${AppFormatters.projectTypeLabel(item.type)} • ${item.companyName ?? companyNamesById[item.companyId] ?? item.companyId}',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(code: item.state),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _WorkflowPipelineStepper(currentStepIndex: stepIdx),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            if (next != null)
                              ElevatedButton.icon(
                                onPressed: isBusy
                                    ? null
                                    : () => _promptAndTransition(
                                          context,
                                          item,
                                          next,
                                        ),
                                icon: const Icon(
                                  Icons.arrow_circle_left_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  'انتقال إلى: ${AppFormatters.statusLabel(next)}',
                                ),
                              ),
                            OutlinedButton.icon(
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (_) => _CreateEvaluationDialog(
                                  initialCaseId: item.id,
                                ),
                              ),
                              icon: const Icon(
                                Icons.assessment_rounded,
                                size: 18,
                              ),
                              label: Text(
                                next == null
                                    ? 'إضافة / عرض تقييم مهني'
                                    : 'تقييم مهني',
                              ),
                            ),
                          ],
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
    );
  }
}

class _WorkflowPipelineStepper extends StatelessWidget {
  const _WorkflowPipelineStepper({required this.currentStepIndex});

  final int currentStepIndex;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < CompanyCase.workflowOrder.length; i++)
          Builder(
            builder: (context) {
              final isDone = i < currentStepIndex;
              final isCurrent = i == currentStepIndex;
              final bg = isDone
                  ? AppColors.successBg
                  : (isCurrent ? AppColors.infoBg : AppColors.surfaceBlue);
              final fg = isDone
                  ? AppColors.success
                  : (isCurrent ? AppColors.primary : AppColors.textSecondary);

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCurrent ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDone
                          ? Icons.check_circle_rounded
                          : (isCurrent
                              ? Icons.radio_button_checked_rounded
                              : Icons.circle_outlined),
                      size: 14,
                      color: fg,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${AppFormatters.formatNumber(i + 1)}. ${AppFormatters.statusLabel(CompanyCase.workflowOrder[i])}',
                      style: textTheme.labelSmall?.copyWith(
                        color: isCurrent
                            ? AppColors.primary
                            : (isDone
                                ? AppColors.textPrimary
                                : AppColors.textSecondary),
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ProfessionalEvaluationsTab extends ConsumerStatefulWidget {
  const _ProfessionalEvaluationsTab();

  @override
  ConsumerState<_ProfessionalEvaluationsTab> createState() =>
      _ProfessionalEvaluationsTabState();
}

class _ProfessionalEvaluationsTabState
    extends ConsumerState<_ProfessionalEvaluationsTab> {
  final _caseFilterController = TextEditingController();

  @override
  void dispose() {
    _caseFilterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final evalsAsync = ref.watch(professionalEvaluationsProvider);
    final cases = ref.watch(companyCasesListProvider).valueOrNull ?? const [];
    final students =
        ref.watch(studentsDirectoryProvider).valueOrNull ?? const [];
    final casesById = <String, String>{for (final c in cases) c.id: c.title};
    final studentsById = <String, StudentSummary>{
      for (final s in students) s.id: s,
    };
    final selectedCaseId = ref.watch(selectedEvalCaseIdProvider);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        PageToolbar(
          title: 'سجل التقييم المهني',
          subtitle:
              'تقييم مهني مستقل من الشركة (٠ - ١٠٠٪) دون دمج مع الدرجات الأكاديمية — الملاحظات قبل النسبة',
          trailing: ElevatedButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const _CreateEvaluationDialog(),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('تقييم جديد'),
          ),
          bottom: Row(
            children: [
              Expanded(
                child: cases.isNotEmpty
                    ? DropdownButtonFormField<String>(
                        initialValue: selectedCaseId.isEmpty
                            ? ''
                            : (casesById.containsKey(selectedCaseId)
                                ? selectedCaseId
                                : ''),
                        decoration: const InputDecoration(
                          labelText: 'تصفية حسب الحالة',
                          prefixIcon: Icon(Icons.filter_alt_rounded),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: '',
                            child: Text('كل الحالات'),
                          ),
                          ...cases.map(
                            (c) => DropdownMenuItem<String>(
                              value: c.id,
                              child: Text(c.title),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          ref
                              .read(selectedEvalCaseIdProvider.notifier)
                              .state = v ?? '';
                        },
                      )
                    : TextField(
                        controller: _caseFilterController,
                        decoration: const InputDecoration(
                          hintText: 'تصفية بمعرّف الحالة (اختياري)...',
                          prefixIcon: Icon(Icons.filter_alt_rounded),
                          isDense: true,
                        ),
                        onSubmitted: (v) {
                          ref
                              .read(selectedEvalCaseIdProvider.notifier)
                              .state = v.trim();
                        },
                      ),
              ),
              if (cases.isEmpty) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    ref.read(selectedEvalCaseIdProvider.notifier).state =
                        _caseFilterController.text.trim();
                  },
                  child: const Text('تطبيق'),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: evalsAsync.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              message: error is Failure
                  ? error.message
                  : 'تعذر تحميل التقييمات المهنية',
              isInDevelopment: error is FeatureNotAvailableFailure,
              onRetry: () => ref.invalidate(professionalEvaluationsProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const EmptyView(
                  title: 'لا توجد تقييمات مهنية مسجلة',
                  icon: Icons.assessment_rounded,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final ev = items[index];
                  final student = studentsById[ev.studentId];
                  final caseTitle = casesById[ev.caseId] ?? ev.caseId;
                  final studentDisplay = student != null
                      ? '${student.fullName} (${student.email})'
                      : ev.studentId;
                  return SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الحالة: $caseTitle',
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'الطالب: $studentDisplay',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(
                              code: ev.published ? 'PUBLISHED' : 'DRAFT',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Written notes MUST appear BEFORE the percentage score per §6.6
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBlue,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الملاحظات المهنية المكتوبة',
                                style: textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (ev.notes == null || ev.notes!.isEmpty)
                                    ? 'لا توجد ملاحظات مكتوبة'
                                    : ev.notes!,
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (ev.scorePercent.clamp(0, 100)) / 100,
                                  minHeight: 8,
                                  backgroundColor: AppColors.surfaceBlue,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    ev.scorePercent >= 75
                                        ? AppColors.success
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              AppFormatters.formatPercent(ev.scorePercent),
                              style: textTheme.titleLarge,
                            ),
                          ],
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
    );
  }
}

class _CreateCompanyDialog extends ConsumerStatefulWidget {
  const _CreateCompanyDialog();

  @override
  ConsumerState<_CreateCompanyDialog> createState() =>
      _CreateCompanyDialogState();
}

class _CreateCompanyDialogState extends ConsumerState<_CreateCompanyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final (ok, msg) = await ref.read(companiesActionsProvider).createCompany(
          name: _nameController.text,
          contactEmail: _emailController.text,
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
    final isBusy = ref.watch(companiesActionBusyProvider);
    return AlertDialog(
      title: const Text('إضافة شركة شريكة'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              enabled: !isBusy,
              validator: (v) =>
                  AppValidators.validateRequired(v, label: 'اسم الشركة'),
              decoration: const InputDecoration(labelText: 'اسم الشركة *'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              enabled: !isBusy,
              textDirection: TextDirection.ltr,
              validator: AppValidators.validateEmail,
              decoration: const InputDecoration(labelText: 'بريد التواصل *'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error),
              ),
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

class _CreateCaseDialog extends ConsumerStatefulWidget {
  const _CreateCaseDialog({this.initialCompanyId});

  final String? initialCompanyId;

  @override
  ConsumerState<_CreateCaseDialog> createState() => _CreateCaseDialogState();
}

class _CreateCaseDialogState extends ConsumerState<_CreateCaseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _companyIdController = TextEditingController();
  final _titleController = TextEditingController();
  String? _selectedCompanyId;
  String _type = 'SOLO';
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedCompanyId = widget.initialCompanyId;
    if (widget.initialCompanyId != null) {
      _companyIdController.text = widget.initialCompanyId!;
    }
  }

  @override
  void dispose() {
    _companyIdController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final companyId = _selectedCompanyId ?? _companyIdController.text;
    final (ok, msg) = await ref.read(companiesActionsProvider).createCase(
          companyId: companyId,
          title: _titleController.text,
          type: _type,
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
    final isBusy = ref.watch(companiesActionBusyProvider);
    final companies = ref.watch(companiesListProvider).valueOrNull ?? const [];

    return AlertDialog(
      title: const Text('إنشاء حالة شركة'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (companies.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: (_selectedCompanyId != null &&
                        companies.any((c) => c.id == _selectedCompanyId))
                    ? _selectedCompanyId
                    : null,
                decoration: const InputDecoration(labelText: 'الشركة الشريكة *'),
                items: companies
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'يرجى اختيار الشركة' : null,
                onChanged: isBusy
                    ? null
                    : (v) => setState(() => _selectedCompanyId = v),
              )
            else
              TextFormField(
                controller: _companyIdController,
                enabled: !isBusy,
                validator: (v) =>
                    AppValidators.validateRequired(v, label: 'معرّف الشركة'),
                decoration: const InputDecoration(labelText: 'معرّف الشركة *'),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              enabled: !isBusy,
              validator: (v) =>
                  AppValidators.validateRequired(v, label: 'عنوان الحالة'),
              decoration: const InputDecoration(labelText: 'عنوان الحالة *'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('فردي'),
                  selected: _type == 'SOLO',
                  onSelected: (_) => setState(() => _type = 'SOLO'),
                ),
                ChoiceChip(
                  label: const Text('جماعي'),
                  selected: _type == 'TEAM',
                  onSelected: (_) => setState(() => _type = 'TEAM'),
                ),
              ],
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
          child: const Text('إنشاء'),
        ),
      ],
    );
  }
}

class _CreateEvaluationDialog extends ConsumerStatefulWidget {
  const _CreateEvaluationDialog({this.initialCaseId});

  final String? initialCaseId;

  @override
  ConsumerState<_CreateEvaluationDialog> createState() =>
      _CreateEvaluationDialogState();
}

class _CreateEvaluationDialogState
    extends ConsumerState<_CreateEvaluationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _caseIdController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _scoreController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedCaseId;
  String? _selectedStudentId;
  bool _useManualStudentId = false;
  bool _published = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedCaseId = widget.initialCaseId;
    if (widget.initialCaseId != null) {
      _caseIdController.text = widget.initialCaseId!;
    }
  }

  @override
  void dispose() {
    _caseIdController.dispose();
    _studentIdController.dispose();
    _scoreController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final caseId = _selectedCaseId ?? _caseIdController.text;
    final studentId = (!_useManualStudentId && _selectedStudentId != null)
        ? _selectedStudentId!
        : _studentIdController.text;
    final score = int.parse(_scoreController.text.trim());
    final (ok, msg) = await ref.read(companiesActionsProvider).createEvaluation(
          caseId: caseId,
          studentId: studentId,
          scorePercent: score,
          notes: _notesController.text,
          published: _published,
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
    final isBusy = ref.watch(companiesActionBusyProvider);
    final cases = ref.watch(companyCasesListProvider).valueOrNull ?? const [];
    final students =
        ref.watch(studentsDirectoryProvider).valueOrNull ?? const [];

    return AlertDialog(
      title: const Text('إضافة تقييم مهني'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cases.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: (_selectedCaseId != null &&
                          cases.any((c) => c.id == _selectedCaseId))
                      ? _selectedCaseId
                      : null,
                  decoration: const InputDecoration(labelText: 'الحالة *'),
                  items: cases
                      .map(
                        (c) => DropdownMenuItem<String>(
                          value: c.id,
                          child: Text(c.title),
                        ),
                      )
                      .toList(),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'يرجى اختيار الحالة' : null,
                  onChanged: isBusy
                      ? null
                      : (v) => setState(() => _selectedCaseId = v),
                )
              else
                TextFormField(
                  controller: _caseIdController,
                  enabled: !isBusy,
                  validator: (v) =>
                      AppValidators.validateRequired(v, label: 'معرّف الحالة'),
                  decoration: const InputDecoration(labelText: 'معرّف الحالة *'),
                ),
              const SizedBox(height: 10),
              if (students.isNotEmpty && !_useManualStudentId)
                DropdownButtonFormField<String>(
                  initialValue: _selectedStudentId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'الطالب *'),
                  items: students
                      .map(
                        (s) => DropdownMenuItem<String>(
                          value: s.id,
                          child: Text(
                            '${s.fullName} — ${s.email}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'يرجى اختيار الطالب' : null,
                  onChanged: isBusy
                      ? null
                      : (v) => setState(() => _selectedStudentId = v),
                )
              else
                TextFormField(
                  controller: _studentIdController,
                  enabled: !isBusy,
                  validator: (v) =>
                      AppValidators.validateRequired(v, label: 'معرّف الطالب'),
                  decoration: const InputDecoration(labelText: 'معرّف الطالب *'),
                ),
              if (students.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: isBusy
                        ? null
                        : () => setState(
                              () => _useManualStudentId = !_useManualStudentId,
                            ),
                    child: Text(
                      _useManualStudentId
                          ? 'الاختيار من قائمة الطلاب'
                          : 'إدخال المعرّف يدوياً',
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _notesController,
                enabled: !isBusy,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'الملاحظات المهنية (تظهر للطالب قبل النسبة)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _scoreController,
                enabled: !isBusy,
                keyboardType: TextInputType.number,
                validator: AppValidators.validateScore,
                decoration: const InputDecoration(
                  labelText: 'النسبة المئوية (٠ - ١٠٠) *',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('نشر التقييم للطالب'),
                value: _published,
                onChanged:
                    isBusy ? null : (v) => setState(() => _published = v),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: AppColors.error)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isBusy ? null : () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: isBusy ? null : _submit,
          child: const Text('حفظ التقييم'),
        ),
      ],
    );
  }
}
