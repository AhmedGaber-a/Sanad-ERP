import '../../../../core/error/failure.dart';
import '../entities/practical_project.dart';
import '../repositories/projects_repository.dart';

class GetProjectsUseCase {
  const GetProjectsUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<List<PracticalProject>>> call() => _repository.getProjects();
}

class CreateProjectUseCase {
  const CreateProjectUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<PracticalProject>> call({
    required String title,
    required String description,
    required String type,
    required String domain,
    required bool isPublished,
    required bool isGeneral,
    String? academicOfferingId,
  }) {
    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    if (trimmedTitle.isEmpty || trimmedDesc.isEmpty) {
      return Future.value(
        const Err(ValidationFailure('يرجى إدخال عنوان المشروع ووصفه')),
      );
    }
    if (!isGeneral &&
        (academicOfferingId == null || academicOfferingId.trim().isEmpty)) {
      return Future.value(
        const Err(
          ValidationFailure('يرجى إدخال معرّف الشعبة الدراسية أو اختيار عام'),
        ),
      );
    }
    return _repository.createProject(
      title: trimmedTitle,
      description: trimmedDesc,
      type: type,
      domain: domain.trim(),
      isPublished: isPublished,
      isGeneral: isGeneral,
      academicOfferingId: isGeneral ? null : academicOfferingId?.trim(),
    );
  }
}
