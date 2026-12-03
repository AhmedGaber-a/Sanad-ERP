/// Domain-layer failure types (pure Dart; independent of Flutter and Dio).
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تعذر الاتصال بالسيرفر']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى',
  ]);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([
    super.message = 'ليس لديك صلاحية تنفيذ هذا الإجراء',
  ]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'العنصر المطلوب غير موجود']);
}

class ConflictFailure extends Failure {
  const ConflictFailure([
    super.message = 'تعارض في البيانات: تم تنفيذ الإجراء مسبقاً أو التسلسل غير صالح',
  ]);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'البيانات المدخلة غير صالحة']);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([
    super.message = 'محاولات كتير، حاول بعد شوية',
  ]);
}

class ServiceUnavailableFailure extends Failure {
  const ServiceUnavailableFailure([
    super.message = 'الخدمة غير متاحة حالياً',
  ]);
}

class FeatureNotAvailableFailure extends Failure {
  const FeatureNotAvailableFailure([super.message = 'الميزة قيد التطوير']);
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'حدث خطأ في السيرفر، حاول لاحقاً',
  ]);
}

/// Lightweight pure-Dart result wrapper returned by domain repositories & use cases.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Err<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    return switch (self) {
      Success<T>(data: final data) => success(data),
      Err<T>(failure: final err) => failure(err),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
