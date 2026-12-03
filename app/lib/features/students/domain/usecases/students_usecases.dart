import '../../../../core/error/failure.dart';
import '../entities/student.dart';
import '../repositories/students_repository.dart';

class GetStudentsUseCase {
  const GetStudentsUseCase(this._repository);

  final StudentsRepository _repository;

  Future<Result<PaginatedStudents>> call({
    String search = '',
    int page = 1,
    int limit = 20,
  }) =>
      _repository.getStudents(
        search: search.trim(),
        page: page,
        limit: limit,
      );
}

class GetStudentDetailUseCase {
  const GetStudentDetailUseCase(this._repository);

  final StudentsRepository _repository;

  Future<Result<StudentDetail>> call(String id) =>
      _repository.getStudentDetail(id.trim());
}
