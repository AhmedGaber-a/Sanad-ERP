import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/students_repository.dart';
import '../datasources/students_remote_datasource.dart';

class StudentsRepositoryImpl implements StudentsRepository {
  const StudentsRepositoryImpl(this._remoteDatasource);

  final StudentsRemoteDatasource _remoteDatasource;

  @override
  Future<Result<PaginatedStudents>> getStudents({
    String search = '',
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final result = await _remoteDatasource.fetchStudents(
        search: search,
        page: page,
        limit: limit,
      );
      return Success(result);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<StudentDetail>> getStudentDetail(String id) async {
    try {
      final detail = await _remoteDatasource.fetchStudentDetail(id);
      return Success(detail);
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }
}
