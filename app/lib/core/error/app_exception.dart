/// Base typed exception for all data-layer errors.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'تعذر الاتصال بالسيرفر',
  ]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'الإيميل أو الباسورد غير صحيح',
  ]) : super(statusCode: 401);
}

class ForbiddenException extends AppException {
  const ForbiddenException([
    super.message = 'ليس لديك صلاحية تنفيذ هذا الإجراء',
  ]) : super(statusCode: 403);
}

class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'العنصر المطلوب غير موجود',
  ]) : super(statusCode: 404);
}

class ConflictException extends AppException {
  const ConflictException([
    super.message = 'تعارض في البيانات: تم تنفيذ الإجراء مسبقاً أو التسلسل غير صالح',
  ]) : super(statusCode: 409);
}

class ValidationException extends AppException {
  const ValidationException([
    super.message = 'البيانات المدخلة غير صالحة',
  ]) : super(statusCode: 400);
}

class RateLimitException extends AppException {
  const RateLimitException([
    super.message = 'محاولات كتير، حاول بعد شوية',
    int? statusCode,
  ]) : super(statusCode: statusCode ?? 429);
}

class ServiceUnavailableException extends AppException {
  const ServiceUnavailableException([
    super.message = 'الخدمة غير متاحة حالياً',
  ]) : super(statusCode: 503);
}

class FeatureNotAvailableException extends AppException {
  const FeatureNotAvailableException([
    super.message = 'الميزة قيد التطوير',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'حدث خطأ في السيرفر، حاول لاحقاً',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}
