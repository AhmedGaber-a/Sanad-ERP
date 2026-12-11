import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/student.dart';
import '../../domain/repositories/students_repository.dart';
import '../../domain/usecases/students_usecases.dart';

/// Overridden at app root so presentation never imports `data`.
final studentsRepositoryProvider = Provider<StudentsRepository>(
  (ref) => throw UnimplementedError(
    'studentsRepositoryProvider must be overridden',
  ),
);

final getStudentsUseCaseProvider = Provider<GetStudentsUseCase>(
  (ref) => GetStudentsUseCase(ref.watch(studentsRepositoryProvider)),
);

final getStudentDetailUseCaseProvider = Provider<GetStudentDetailUseCase>(
  (ref) => GetStudentDetailUseCase(ref.watch(studentsRepositoryProvider)),
);

class StudentsQuery {
  const StudentsQuery({
    this.search = '',
    this.page = 1,
  });

  final String search;
  final int page;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentsQuery &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          page == other.page;

  @override
  int get hashCode => Object.hash(search, page);
}

final studentsQueryProvider = StateProvider<StudentsQuery>(
  (ref) => const StudentsQuery(),
);

final studentsListProvider =
    FutureProvider.autoDispose<PaginatedStudents>((ref) async {
  final query = ref.watch(studentsQueryProvider);
  final result = await ref.watch(getStudentsUseCaseProvider)(
    search: query.search,
    page: query.page,
  );
  return result.when(
    success: (data) => data,
    failure: (failure) => throw failure,
  );
});

final studentDetailProvider =
    FutureProvider.autoDispose.family<StudentDetail, String>((ref, id) async {
  final result = await ref.watch(getStudentDetailUseCaseProvider)(id);
  return result.when(
    success: (data) => data,
    failure: (failure) => throw failure,
  );
});

/// Lightweight student directory (up to 100 items) used for picker dropdowns
/// and ID-to-name resolution across modules without manual CUID typing.
final studentsDirectoryProvider =
    FutureProvider.autoDispose<List<StudentSummary>>((ref) async {
  final result = await ref.watch(getStudentsUseCaseProvider)(
    search: '',
    page: 1,
    limit: 100,
  );
  return result.when(
    success: (data) => data.items,
    failure: (_) => const <StudentSummary>[],
  );
});
