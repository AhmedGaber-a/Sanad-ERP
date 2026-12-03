import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/practical_project.dart';
import '../models/practical_project_model.dart';

abstract interface class ProjectsRemoteDatasource {
  Future<List<PracticalProject>> fetchProjects();

  Future<PracticalProject> createProject({
    required String title,
    required String description,
    required String type,
    required String domain,
    required bool isPublished,
    required bool isGeneral,
    String? academicOfferingId,
  });
}

class ProjectsRemoteDatasourceImpl implements ProjectsRemoteDatasource {
  const ProjectsRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<PracticalProject>> fetchProjects() async {
    final json = await _client.getMap(AppConstants.projectsV2Path);
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => PracticalProjectModel.fromJson(e).entity)
        .toList();
  }

  @override
  Future<PracticalProject> createProject({
    required String title,
    required String description,
    required String type,
    required String domain,
    required bool isPublished,
    required bool isGeneral,
    String? academicOfferingId,
  }) async {
    final json = await _client.postMap(
      AppConstants.projectsV2Path,
      data: <String, dynamic>{
        'title': title,
        'description': description,
        'type': type,
        'domain': domain,
        'isPublished': isPublished,
        'visibility': isGeneral ? 'PUBLIC' : 'COURSE_ENROLLED',
        if (!isGeneral && academicOfferingId != null)
          'academicOfferingId': academicOfferingId,
      },
    );
    return PracticalProjectModel.fromJson(json).entity;
  }
}
