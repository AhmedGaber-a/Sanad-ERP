import '../../../../core/error/failure.dart';
import '../entities/student.dart';

abstract interface class StudentsRepository {
  Future<Result<PaginatedStudents>> getStudents({
    String search = '',
    int page = 1,
    int limit = 20,
  });

  Future<Result<StudentDetail>> getStudentDetail(String id);
}
