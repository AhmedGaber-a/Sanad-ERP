import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_constants.dart';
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
import '../../domain/entities/practical_project.dart';
import '../providers/projects_providers.dart';

class ProjectsPage extends ConsumerStatefulWidget {
  const ProjectsPage({super.key});

  @override
  ConsumerState<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends ConsumerState<ProjectsPage> {
  final _searchController = TextEditingController();
  String _search = '';
  String _typeFilter = 'ALL';
  String _statusFilter = 'ALL';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PracticalProject> _applyFilters(List<PracticalProject> items) {
    return items.where((p) {
      if (_typeFilter != 'ALL' && p.type.toUpperCase() != _typeFilter) {
        return false;
      }
      if (_statusFilter == 'PUBLISHED' && !p.isPublished) return false;
      if (_statusFilter == 'DRAFT' && p.isPublished) return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        return p.title.toLowerCase().contains(q) ||
            p.domain.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectsListProvider);
    final count = projectsAsync.maybeWhen(
      data: (items) => _applyFilters(items).length,
      orElse: () => null,
    );

    return AppScaffold(
      title: 'المشاريع العملية',
      subtitle: 'نشر الحالات العملية الفردية والجماعية وتنظيم نشرها',
      currentRoute: AppRoutes.projects,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(projectsListProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'تحديث',
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add_rounded),
        label: const Text('حالة عملية جديدة'),
      ),
      body: Column(
        children: [
          PageToolbar(
            title: 'قائمة الحالات العملية',
            countLabel: count == null
                ? null
                : 'الإجمالي: ${AppFormatters.formatNumber(count)}',
            trailing: ElevatedButton.icon(
              onPressed: () => _openCreateDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إنشاء حالة'),
            ),
            bottom: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (code, label) in const [
                      ('ALL', 'كل الأنواع'),
                      ('SOLO', 'فردي'),
                      ('TEAM', 'جماعي'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _typeFilter == code,
                        onSelected: (_) => setState(() => _typeFilter = code),
                      ),
                    const SizedBox(width: 8),
                    for (final (code, label) in const [
                      ('ALL', 'كل الحالات'),
                      ('PUBLISHED', 'منشور'),
                      ('DRAFT', 'مسودة'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _statusFilter == code,
                        onSelected: (_) => setState(() => _statusFilter = code),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _search = v.trim()),
                  decoration: const InputDecoration(
                    hintText: 'ابحث بعنوان الحالة أو المجال...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: projectsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : 'تعذر تحميل المشاريع العملية',
                isInDevelopment: error is FeatureNotAvailableFailure,
                onRetry: () => ref.invalidate(projectsListProvider),
              ),
              data: (rawItems) {
                final items = _applyFilters(rawItems);
                if (items.isEmpty) {
                  return EmptyView(
                    title: 'لا توجد حالات عملية مطابقة',
                    icon: Icons.work_outline_rounded,
                    action: ElevatedButton.icon(
                      onPressed: () => _openCreateDialog(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('إنشاء حالة عملية'),
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 900 ? 2 : 1;
                    if (columns == 1) {
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _ProjectCard(project: items[index]),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 88),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          for (final project in items)
                            SizedBox(
                              width: (constraints.maxWidth - 48 - 16) / 2,
                              child: _ProjectCard(project: project),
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

  Future<void> _openCreateDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _CreateProjectDialog(),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final PracticalProject project;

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
                decoration: BoxDecoration(
                  color: AppColors.surfaceBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.work_outline_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(project.title, style: textTheme.titleMedium),
              ),
              StatusBadge(
                code: project.isPublished ? 'PUBLISHED' : 'DRAFT',
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (project.description.isNotEmpty)
            Text(
              project.description,
              style: textTheme.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(
                code: project.type,
                customLabel: AppFormatters.projectTypeLabel(project.type),
                tone: StatusTone.info,
              ),
              if (project.domain.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBlue,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    project.domain,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  project.visibility == 'PUBLIC'
                      ? 'حالة عامة'
                      : 'مقرر (${project.academicOfferingId ?? "—"})',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CreateProjectDialog extends ConsumerStatefulWidget {
  const _CreateProjectDialog();

  @override
  ConsumerState<_CreateProjectDialog> createState() =>
      _CreateProjectDialogState();
}

class _CreateProjectDialogState extends ConsumerState<_CreateProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _domainController = TextEditingController();
  final _offeringController = TextEditingController();

  String _type = 'SOLO';
  bool _isGeneral = true;
  bool _isPublished = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _domainController.dispose();
    _offeringController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);

    final (ok, error) = await ref.read(projectActionsProvider).create(
          title: _titleController.text,
          description: _descController.text,
          type: _type,
          domain: _domainController.text,
          isPublished: _isPublished,
          isGeneral: _isGeneral,
          academicOfferingId: _offeringController.text,
        );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إنشاء الحالة العملية بنجاح')),
      );
    } else {
      setState(
        () => _errorMessage = error ?? AppConstants.inDevelopmentMessage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(projectCreatingProvider);
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('إنشاء حالة عملية جديدة', style: textTheme.titleLarge),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  enabled: !isSubmitting,
                  validator: (v) =>
                      AppValidators.validateRequired(v, label: 'عنوان الحالة'),
                  decoration: const InputDecoration(
                    labelText: 'عنوان الحالة *',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  enabled: !isSubmitting,
                  maxLines: 3,
                  validator: (v) =>
                      AppValidators.validateRequired(v, label: 'وصف الحالة'),
                  decoration: const InputDecoration(
                    labelText: 'الوصف والمتطلبات *',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _domainController,
                  enabled: !isSubmitting,
                  validator: (v) =>
                      AppValidators.validateRequired(v, label: 'المجال'),
                  decoration: const InputDecoration(
                    labelText: 'المجال *',
                    hintText: 'اختر مجالاً أو اكتب تخصصاً مخصصاً',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final d in const [
                      'برمجة وتطبيقات',
                      'أمن سيبراني',
                      'الحوسبة السحابية',
                      'إنترنت الأشياء',
                      'متعدد التخصصات',
                    ])
                      ActionChip(
                        label: Text(d, style: textTheme.labelSmall),
                        backgroundColor: AppColors.surfaceBlue,
                        onPressed: isSubmitting
                            ? null
                            : () => setState(() => _domainController.text = d),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('نوع التنفيذ:', style: textTheme.labelLarge),
                const SizedBox(height: 6),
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
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('حالة عامة (غير مرتبطة بمقرر)'),
                  value: _isGeneral,
                  onChanged: isSubmitting
                      ? null
                      : (v) => setState(() => _isGeneral = v),
                ),
                if (!_isGeneral) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _offeringController,
                    enabled: !isSubmitting,
                    validator: (v) => _isGeneral
                        ? null
                        : AppValidators.validateRequired(
                            v,
                            label: 'معرّف المقرر / الشعبة',
                          ),
                    decoration: const InputDecoration(
                      labelText: 'معرّف الشعبة الدراسية *',
                    ),
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('نشر مباشر (إلغاء التفعيل = مسودة)'),
                  value: _isPublished,
                  onChanged: isSubmitting
                      ? null
                      : (v) => setState(() => _isPublished = v),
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
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('إلغاء'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: isSubmitting ? null : _submit,
                      child: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.background,
                              ),
                            )
                          : const Text('حفظ الحالة'),
                    ),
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
