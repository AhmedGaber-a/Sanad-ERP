import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/student.dart';
import '../models/student_model.dart';

abstract interface class StudentsRemoteDatasource {
  Future<PaginatedStudents> fetchStudents({
    required String search,
    required int page,
    required int limit,
  });

  Future<StudentDetail> fetchStudentDetail(String id);
}

class StudentsRemoteDatasourceImpl implements StudentsRemoteDatasource {
  const StudentsRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<PaginatedStudents> fetchStudents({
    required String search,
    required int page,
    required int limit,
  }) async {
    final json = await _client.getMap(
      AppConstants.studentsPath,
      queryParameters: <String, dynamic>{
        'search': search,
        'page': page,
        'limit': limit,
      },
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => StudentSummaryModel.fromJson(e).toEntity())
        .toList();
    return PaginatedStudents(
      items: items,
      total: (json['total'] as num?)?.toInt() ?? items.length,
      page: (json['page'] as num?)?.toInt() ?? page,
      limit: (json['limit'] as num?)?.toInt() ?? limit,
    );
  }

  @override
  Future<StudentDetail> fetchStudentDetail(String id) async {
    final json = await _client.getMap(AppConstants.studentDetailsPath(id));
    return StudentDetailModel.fromJson(json).detail;
  }
}
