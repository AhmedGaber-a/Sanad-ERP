import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanad_erp/core/error/app_exception.dart';
import 'package:sanad_erp/core/network/error_mapper.dart';

void main() {
  DioException buildBadResponse({
    required int statusCode,
    required String path,
    dynamic data,
  }) {
    final options = RequestOptions(path: path);
    return DioException(
      requestOptions: options,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: statusCode,
        data: data,
      ),
      type: DioExceptionType.badResponse,
    );
  }

  group('ErrorMapper.mapDioException', () {
    test('maps login 400 to Arabic missing credentials message', () {
      final err = buildBadResponse(
        statusCode: 400,
        path: '/api/erp/auth/login',
        data: {'error': 'Email and password are required'},
      );
      final mapped = ErrorMapper.mapDioException(err, isLogin: true);
      expect(mapped, isA<ValidationException>());
      expect(mapped.message, 'أدخل الإيميل والباسورد');
    });

    test('maps login 401 to Arabic invalid credentials message', () {
      final err = buildBadResponse(
        statusCode: 401,
        path: '/api/erp/auth/login',
        data: {'error': 'Invalid email or password'},
      );
      final mapped = ErrorMapper.mapDioException(err, isLogin: true);
      expect(mapped, isA<UnauthorizedException>());
      expect(mapped.message, 'الإيميل أو الباسورد غير صحيح');
    });

    test('maps 423 and 429 to rate limit Arabic message', () {
      for (final code in [423, 429]) {
        final err = buildBadResponse(
          statusCode: code,
          path: '/api/erp/auth/login',
          data: {'error': 'Too many attempts'},
        );
        final mapped = ErrorMapper.mapDioException(err, isLogin: true);
        expect(mapped, isA<RateLimitException>());
        expect(mapped.message, 'محاولات كتير، حاول بعد شوية');
      }
    });

    test('maps 503 to service unavailable Arabic message', () {
      final err = buildBadResponse(
        statusCode: 503,
        path: '/api/erp/auth/login',
        data: {'error': 'ERP is not configured'},
      );
      final mapped = ErrorMapper.mapDioException(err, isLogin: true);
      expect(mapped, isA<ServiceUnavailableException>());
      expect(mapped.message, 'الخدمة غير متاحة حالياً');
    });

    test('maps connectionTimeout and connectionError to network message', () {
      final timeoutErr = DioException(
        requestOptions: RequestOptions(path: '/api/erp/submissions'),
        type: DioExceptionType.connectionTimeout,
      );
      final connectionErr = DioException(
        requestOptions: RequestOptions(path: '/api/erp/submissions'),
        type: DioExceptionType.connectionError,
      );

      expect(ErrorMapper.mapDioException(timeoutErr), isA<NetworkException>());
      expect(
        ErrorMapper.mapDioException(timeoutErr).message,
        'تعذر الاتصال بالسيرفر',
      );
      expect(
        ErrorMapper.mapDioException(connectionErr).message,
        'تعذر الاتصال بالسيرفر',
      );
    });

    test('maps HTML 404 and 501 to in-development, and JSON 404 to NotFound',
        () {
      final v2Html404 = buildBadResponse(
        statusCode: 404,
        path: '/api/erp/v2/projects',
        data: '<!DOCTYPE html><html>404</html>',
      );
      final studentsHtml404 = buildBadResponse(
        statusCode: 404,
        path: '/api/erp/students',
        data: '<html>Not Found</html>',
      );
      final v2NotImplemented = buildBadResponse(
        statusCode: 501,
        path: '/api/erp/v2/audit',
        data: {'error': 'Not implemented'},
      );
      final v2Entity404 = buildBadResponse(
        statusCode: 404,
        path: '/api/erp/v2/cases',
        data: {'error': 'Partner company not found'},
      );

      for (final err in [v2Html404, studentsHtml404, v2NotImplemented]) {
        final mapped = ErrorMapper.mapDioException(err);
        expect(mapped, isA<FeatureNotAvailableException>());
        expect(mapped.message, 'الميزة قيد التطوير');
      }

      final notFoundMapped = ErrorMapper.mapDioException(v2Entity404);
      expect(notFoundMapped, isA<NotFoundException>());
    });

    test('maps JSON 404 on student details to NotFoundException', () {
      final detail404 = buildBadResponse(
        statusCode: 404,
        path: '/api/erp/students/stu_123',
        data: {'error': 'Student not found'},
      );
      final mapped = ErrorMapper.mapDioException(detail404);
      expect(mapped, isA<NotFoundException>());
    });

    test('maps 409 to ConflictException', () {
      final conflict = buildBadResponse(
        statusCode: 409,
        path: '/api/erp/v2/cases/1/transition',
        data: {'error': 'Out of order transition'},
      );
      final mapped = ErrorMapper.mapDioException(conflict);
      expect(mapped, isA<ConflictException>());
    });
  });

  group('ErrorMapper.ensureJsonMap', () {
    test('throws FeatureNotAvailableException when response is HTML', () {
      final options = RequestOptions(path: '/api/erp/v2/tickets');
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        data: '<html><body>Not JSON</body></html>',
      );
      expect(
        () => ErrorMapper.ensureJsonMap(response),
        throwsA(isA<FeatureNotAvailableException>()),
      );
    });
  });
}
