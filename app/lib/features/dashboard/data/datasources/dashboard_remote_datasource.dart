import '../../../../core/config/app_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../models/dashboard_summary_model.dart';

abstract interface class DashboardRemoteDatasource {
  Future<DashboardSummary> fetchSummary();
}

class DashboardRemoteDatasourceImpl implements DashboardRemoteDatasource {
  const DashboardRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<DashboardSummary> fetchSummary() async {
    final studentsFuture = _fetchStudentTotal();
    final submissionsFuture = _fetchSubmissionCounts();
    final academicFuture = _fetchAcademicStatus();

    final (totalStudents, studentsInDev) = await studentsFuture;
    final (totalSubmissions, pendingSubmissions) = await submissionsFuture;
    final academicStatus = await academicFuture;

    return DashboardSummary(
      totalStudents: totalStudents,
      studentsInDevelopment: studentsInDev,
      totalSubmissions: totalSubmissions,
      pendingSubmissions: pendingSubmissions,
      academicStatus: academicStatus,
    );
  }

  Future<(int?, bool)> _fetchStudentTotal() async {
    try {
      final json = await _client.getMap(
        AppConstants.studentsPath,
        queryParameters: const <String, dynamic>{
          'search': '',
          'page': 1,
          'limit': 1,
        },
      );
      final total = (json['total'] as num?)?.toInt();
      if (total != null) {
        return (total, false);
      }
      final items = json['items'] as List<dynamic>? ?? const [];
      return (items.length, false);
    } on FeatureNotAvailableException {
      return (null, true);
    }
  }

  Future<(int, int)> _fetchSubmissionCounts() async {
    const types = ['solo', 'team'];
    const statuses = ['PENDING', 'APPROVED', 'REJECTED'];

    final futures = <Future<(String, int)>>[];
    for (final type in types) {
      for (final status in statuses) {
        futures.add(() async {
          final json = await _client.getMap(
            AppConstants.submissionsPath,
            queryParameters: <String, dynamic>{
              'type': type,
              'status': status,
              'limit': AppConstants.maxSubmissionsFetchLimit,
            },
          );
          final items = json['items'] as List<dynamic>? ?? const [];
          return (status, items.length);
        }());
      }
    }

    final counts = await Future.wait(futures);
    var total = 0;
    var pending = 0;
    for (final (status, count) in counts) {
      total += count;
      if (status == 'PENDING') {
        pending += count;
      }
    }
    return (total, pending);
  }

  Future<AcademicStatusSummary?> _fetchAcademicStatus() async {
    try {
      final json = await _client.getMap(AppConstants.academicStatusPath);
      return AcademicStatusModel.fromJson(json).toEntity();
    } on UnauthorizedException {
      rethrow;
    } on AppException {
      return null;
    }
  }
}
