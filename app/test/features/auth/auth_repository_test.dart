import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad_erp/core/error/app_exception.dart';
import 'package:sanad_erp/core/error/failure.dart';
import 'package:sanad_erp/core/storage/secure_token_store.dart';
import 'package:sanad_erp/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sanad_erp/features/auth/data/models/session_model.dart';
import 'package:sanad_erp/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDatasource extends Mock implements AuthRemoteDatasource {}

class MockSecureTokenStore extends Mock implements SecureTokenStore {}

void main() {
  late MockAuthRemoteDatasource remote;
  late MockSecureTokenStore tokenStore;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = MockAuthRemoteDatasource();
    tokenStore = MockSecureTokenStore();
    repository = AuthRepositoryImpl(
      remoteDatasource: remote,
      tokenStore: tokenStore,
    );
  });

  test('login stores only token and returns StaffSession', () async {
    when(
      () => remote.login(
        email: 'admin@sanad.test',
        password: 'password123',
      ),
    ).thenAnswer(
      (_) async => const SessionModel(
        token: 'jwt-token-value',
        role: 'ADMIN',
        email: 'admin@sanad.test',
      ),
    );
    when(() => tokenStore.saveToken('jwt-token-value'))
        .thenAnswer((_) async {});

    final result = await repository.login(
      email: 'admin@sanad.test',
      password: 'password123',
    );

    expect(result.isSuccess, isTrue);
    result.when(
      success: (session) {
        expect(session.token, 'jwt-token-value');
        expect(session.role, 'ADMIN');
        expect(session.email, 'admin@sanad.test');
      },
      failure: (_) => fail('Expected success'),
    );
    verify(() => tokenStore.saveToken('jwt-token-value')).called(1);
    verifyNoMoreInteractions(tokenStore);
  });

  test('login maps UnauthorizedException without saving token', () async {
    when(
      () => remote.login(
        email: 'admin@sanad.test',
        password: 'wrong',
      ),
    ).thenThrow(const UnauthorizedException('الإيميل أو الباسورد غير صحيح'));

    final result = await repository.login(
      email: 'admin@sanad.test',
      password: 'wrong',
    );

    expect(result.isFailure, isTrue);
    result.when(
      success: (_) => fail('Expected failure'),
      failure: (failure) {
        expect(failure, isA<UnauthorizedFailure>());
        expect(failure.message, 'الإيميل أو الباسورد غير صحيح');
      },
    );
    verifyNever(() => tokenStore.saveToken(any()));
  });

  test('logout clears stored token', () async {
    when(() => tokenStore.clearToken()).thenAnswer((_) async {});

    await repository.logout();

    verify(() => tokenStore.clearToken()).called(1);
  });
}
