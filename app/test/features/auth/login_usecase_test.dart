import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad_erp/core/error/failure.dart';
import 'package:sanad_erp/features/auth/domain/entities/staff_session.dart';
import 'package:sanad_erp/features/auth/domain/repositories/auth_repository.dart';
import 'package:sanad_erp/features/auth/domain/usecases/login_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late LoginUseCase useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = LoginUseCase(repository);
  });

  test('returns ValidationFailure when email or password is empty', () async {
    final res = await useCase(email: '   ', password: 'secret');
    expect(res.isFailure, isTrue);
    res.when(
      success: (_) => fail('Expected ValidationFailure'),
      failure: (f) => expect(f, isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  test('normalizes email before delegating to repository', () async {
    const session = StaffSession(
      token: 'tok',
      role: 'ADMIN',
      email: 'staff@sanad.test',
    );
    when(
      () => repository.login(
        email: 'staff@sanad.test',
        password: 'pw',
      ),
    ).thenAnswer((_) async => const Success(session));

    final res = await useCase(email: '  STAFF@Sanad.Test  ', password: 'pw');
    expect(res.isSuccess, isTrue);
    verify(
      () => repository.login(email: 'staff@sanad.test', password: 'pw'),
    ).called(1);
  });
}
