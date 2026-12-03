import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/practical_project.dart';
import '../../domain/repositories/projects_repository.dart';
import '../../domain/usecases/projects_usecases.dart';

final projectsRepositoryProvider = Provider<ProjectsRepository>(
  (ref) => throw UnimplementedError(
    'projectsRepositoryProvider must be overridden',
  ),
);

final getProjectsUseCaseProvider = Provider<GetProjectsUseCase>(
  (ref) => GetProjectsUseCase(ref.watch(projectsRepositoryProvider)),
);

final createProjectUseCaseProvider = Provider<CreateProjectUseCase>(
  (ref) => CreateProjectUseCase(ref.watch(projectsRepositoryProvider)),
);

final projectsListProvider =
    FutureProvider.autoDispose<List<PracticalProject>>((ref) async {
  final result = await ref.watch(getProjectsUseCaseProvider)();
  return result.when(
    success: (items) => items,
    failure: (failure) => throw failure,
  );
});

final projectCreatingProvider = StateProvider<bool>((ref) => false);

final projectActionsProvider = Provider<ProjectActionsController>((ref) {
  return ProjectActionsController(ref);
});

class ProjectActionsController {
  const ProjectActionsController(this._ref);

  final Ref _ref;

  Future<(bool, String?)> create({
    required String title,
    required String description,
    required String type,
    required String domain,
    required bool isPublished,
    required bool isGeneral,
    String? academicOfferingId,
  }) async {
    _ref.read(projectCreatingProvider.notifier).state = true;
    try {
      final result = await _ref.read(createProjectUseCaseProvider)(
        title: title,
        description: description,
        type: type,
        domain: domain,
        isPublished: isPublished,
        isGeneral: isGeneral,
        academicOfferingId: academicOfferingId,
      );
      final outcome = result.when(
        success: (_) {
          _ref.invalidate(projectsListProvider);
          return (true, null);
        },
        failure: (failure) => (false, failure.message),
      );
      return outcome;
    } finally {
      _ref.read(projectCreatingProvider.notifier).state = false;
    }
  }
}
