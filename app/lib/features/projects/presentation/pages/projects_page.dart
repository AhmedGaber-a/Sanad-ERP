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
import '../providers/projects_providers.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsListProvider);

    return AppScaffold(
      title: 'المشاريع العملية',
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
      body: projectsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message:
              error is Failure ? error.message : 'تعذر تحميل المشاريع العملية',
          isInDevelopment: error is FeatureNotAvailableFailure,
          onRetry: () => ref.invalidate(projectsListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyView(
              title: 'لا توجد حالات عملية منشورة بعد',
              icon: Icons.work_outline_rounded,
              action: ElevatedButton.icon(
                onPressed: () => _openCreateDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إنشاء حالة عملية'),
              ),
            );
          }

          final textTheme = Theme.of(context).textTheme;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final project = items[index];
              return Container(
                padding: const EdgeInsets.all(16),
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
                        Expanded(
                          child: Text(project.title, style: textTheme.titleMedium),
                        ),
                        StatusBadge(
                          code: project.isPublished ? 'PUBLISHED' : 'DRAFT',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (project.description.isNotEmpty)
                      Text(
                        project.description,
                        style: textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                          code: project.type,
                          customLabel:
                              AppFormatters.projectTypeLabel(project.type),
                          tone: StatusTone.info,
                        ),
                        if (project.domain.isNotEmpty)
                          Text(
                            'المجال: ${project.domain}',
                            style: textTheme.bodySmall,
                          ),
                        Text(
                          project.visibility == 'PUBLIC'
                              ? 'حالة عامة'
                              : 'مرتبطة بمقرر (${project.academicOfferingId ?? "—"})',
                          style: textTheme.bodySmall,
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
    );
  }

  Future<void> _openCreateDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _CreateProjectDialog(),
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
                            : () => _domainController.text = d,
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
