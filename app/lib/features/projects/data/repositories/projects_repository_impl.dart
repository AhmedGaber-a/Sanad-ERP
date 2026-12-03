import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/practical_project.dart';
import '../../domain/repositories/projects_repository.dart';
import '../datasources/projects_remote_datasource.dart';

class ProjectsRepositoryImpl implements ProjectsRepository {
  const ProjectsRepositoryImpl(this._remoteDatasource);

  final ProjectsRemoteDatasource _remoteDatasource;

  @override
  Future<Result<List<PracticalProject>>> getProjects() async {
    try {
      final items = await _remoteDatasource.fetchProjects();
      return Success(items);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<PracticalProject>> createProject({
    required String title,
    required String description,
    required String type,
    required String domain,
    required bool isPublished,
    required bool isGeneral,
    String? academicOfferingId,
  }) async {
    try {
      final created = await _remoteDatasource.createProject(
        title: title,
        description: description,
        type: type,
        domain: domain,
        isPublished: isPublished,
        isGeneral: isGeneral,
        academicOfferingId: academicOfferingId,
      );
      return Success(created);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
