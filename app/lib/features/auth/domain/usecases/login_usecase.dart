import '../../../../core/error/failure.dart';
import '../entities/staff_session.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<StaffSession>> call({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      return Future.value(
        const Err(ValidationFailure('أدخل الإيميل والباسورد')),
      );
    }
    return _repository.login(
      email: normalizedEmail,
      password: password,
    );
  }
}
