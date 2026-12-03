import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/app_constants.dart';
import '../error/app_exception.dart';
import '../error/failure.dart';

/// Maps Dio network/HTTP errors and unexpected payloads into typed [AppException]
/// instances with user-facing Arabic messages.
abstract final class ErrorMapper {
  static AppException mapDioException(
    DioException error, {
    bool isLogin = false,
  }) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException('تعذر الاتصال بالسيرفر');
      case DioExceptionType.cancel:
        return const NetworkException('تم إلغاء الطلب');
      case DioExceptionType.badCertificate:
        return const NetworkException('تعذر التحقق من أمان الاتصال بالسيرفر');
      case DioExceptionType.unknown:
        if (error.response == null) {
          return const NetworkException('تعذر الاتصال بالسيرفر');
        }
        return _mapBadResponse(
          error.response!,
          path: error.requestOptions.path,
          isLogin: isLogin,
        );
      case DioExceptionType.badResponse:
        final response = error.response;
        if (response == null) {
          return const NetworkException('تعذر الاتصال بالسيرفر');
        }
        return _mapBadResponse(
          response,
          path: error.requestOptions.path,
          isLogin: isLogin,
        );
    }
  }

  static AppException _mapBadResponse(
    Response<dynamic> response, {
    required String path,
    required bool isLogin,
  }) {
    final statusCode = response.statusCode ?? 500;
    final parsedJson = tryExtractJsonMap(response.data);
    final isJsonPayload = parsedJson != null || response.data is List;

    // Part B / undeployed routes: 404/501 or any non-JSON error page -> "الميزة قيد التطوير"
    if (statusCode == 501 ||
        (!isJsonPayload && statusCode >= 400) ||
        (statusCode == 404 && _isFeatureEndpoint(path))) {
      return FeatureNotAvailableException(
        AppConstants.inDevelopmentMessage,
        statusCode,
      );
    }

    switch (statusCode) {
      case 400:
        if (isLogin) {
          return const ValidationException('أدخل الإيميل والباسورد');
        }
        return const ValidationException('البيانات المدخلة غير صالحة');
      case 401:
        if (isLogin) {
          return const UnauthorizedException('الإيميل أو الباسورد غير صحيح');
        }
        return const UnauthorizedException(
          'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى',
        );
      case 403:
        return const ForbiddenException('ليس لديك صلاحية تنفيذ هذا الإجراء');
      case 404:
        return const NotFoundException('العنصر المطلوب غير موجود');
      case 409:
        return const ConflictException(
          'لا يمكن تنفيذ الإجراء: تم التنفيذ مسبقاً أو التسلسل غير صالح',
        );
      case 423:
      case 429:
        return RateLimitException('محاولات كتير، حاول بعد شوية', statusCode);
      case 503:
        return const ServiceUnavailableException('الخدمة غير متاحة حالياً');
      default:
        return ServerException('حدث خطأ في السيرفر، حاول لاحقاً', statusCode);
    }
  }

  /// Ensures a successful response contains a JSON map, otherwise throws
  /// [FeatureNotAvailableException] ("الميزة قيد التطوير").
  static Map<String, dynamic> ensureJsonMap(Response<dynamic> response) {
    final map = tryExtractJsonMap(response.data);
    if (map == null) {
      throw FeatureNotAvailableException(
        AppConstants.inDevelopmentMessage,
        response.statusCode,
      );
    }
    return map;
  }

  /// Extracts a JSON map from response data (Map or JSON-encoded String).
  static Map<String, dynamic>? tryExtractJsonMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    if (data is String) {
      final trimmed = data.trim();
      if (!trimmed.startsWith('{')) {
        return null;
      }
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static bool _isFeatureEndpoint(String path) {
    if (path.startsWith('/api/erp/v2/')) {
      return true;
    }
    // GET /api/erp/students list route is pending Part B, whereas /students/:id exists.
    if (path == AppConstants.studentsPath) {
      return true;
    }
    return false;
  }

  static Failure toFailure(Object error) {
    if (error is Failure) {
      return error;
    }
    if (error is AppException) {
      return switch (error) {
        NetworkException(message: final msg) => NetworkFailure(msg),
        UnauthorizedException(message: final msg) => UnauthorizedFailure(msg),
        ForbiddenException(message: final msg) => ForbiddenFailure(msg),
        NotFoundException(message: final msg) => NotFoundFailure(msg),
        ConflictException(message: final msg) => ConflictFailure(msg),
        ValidationException(message: final msg) => ValidationFailure(msg),
        RateLimitException(message: final msg) => RateLimitFailure(msg),
        ServiceUnavailableException(message: final msg) =>
          ServiceUnavailableFailure(msg),
        FeatureNotAvailableException(message: final msg) =>
          FeatureNotAvailableFailure(msg),
        ServerException(message: final msg) => ServerFailure(msg),
      };
    }
    if (error is DioException) {
      return toFailure(mapDioException(error));
    }
    return const ServerFailure('حدث خطأ غير متوقع، حاول لاحقاً');
  }
}
