import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad_erp/core/config/app_constants.dart';
import 'package:sanad_erp/core/network/auth_interceptor.dart';
import 'package:sanad_erp/core/storage/secure_token_store.dart';

class MockSecureTokenStore extends Mock implements SecureTokenStore {}

class _FakeRequestHandler extends RequestInterceptorHandler {
  RequestOptions? forwarded;

  @override
  void next(RequestOptions requestOptions) {
    forwarded = requestOptions;
  }
}

class _FakeErrorHandler extends ErrorInterceptorHandler {
  DioException? forwarded;

  @override
  void next(DioException err) {
    forwarded = err;
  }
}

void main() {
  late MockSecureTokenStore tokenStore;
  late int unauthorizedCalls;
  late AuthInterceptor interceptor;

  setUp(() {
    tokenStore = MockSecureTokenStore();
    unauthorizedCalls = 0;
    interceptor = AuthInterceptor(
      tokenStore: tokenStore,
      onUnauthorized: () => unauthorizedCalls++,
    );
  });

  test('attaches Bearer token on non-login requests', () async {
    when(() => tokenStore.readToken()).thenAnswer((_) async => 'abc.jwt.tok');

    final options = RequestOptions(path: AppConstants.submissionsPath);
    final handler = _FakeRequestHandler();

    await interceptor.onRequest(options, handler);

    expect(handler.forwarded?.headers['Authorization'], 'Bearer abc.jwt.tok');
  });

  test('does not attach Authorization header on login request', () async {
    final options = RequestOptions(path: AppConstants.loginPath);
    final handler = _FakeRequestHandler();

    await interceptor.onRequest(options, handler);

    verifyNever(() => tokenStore.readToken());
    expect(handler.forwarded?.headers.containsKey('Authorization'), isFalse);
  });

  test('clears token and notifies on 401 for non-login requests', () async {
    when(() => tokenStore.clearToken()).thenAnswer((_) async {});

    final options = RequestOptions(path: AppConstants.submissionsPath);
    final err = DioException(
      requestOptions: options,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: 401,
      ),
      type: DioExceptionType.badResponse,
    );
    final handler = _FakeErrorHandler();

    await interceptor.onError(err, handler);

    verify(() => tokenStore.clearToken()).called(1);
    expect(unauthorizedCalls, 1);
  });

  test('does not clear token on 401 from login endpoint', () async {
    final options = RequestOptions(path: AppConstants.loginPath);
    final err = DioException(
      requestOptions: options,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: 401,
      ),
      type: DioExceptionType.badResponse,
    );
    final handler = _FakeErrorHandler();

    await interceptor.onError(err, handler);

    verifyNever(() => tokenStore.clearToken());
    expect(unauthorizedCalls, 0);
  });
}
