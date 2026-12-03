import '../../../../core/error/failure.dart';
import '../entities/practical_project.dart';

abstract interface class ProjectsRepository {
  Future<Result<List<PracticalProject>>> getProjects();

  Future<Result<PracticalProject>> createProject({
    required String title,
    required String description,
    required String type,
    required String domain,
    required bool isPublished,
    required bool isGeneral,
    String? academicOfferingId,
  });
}
