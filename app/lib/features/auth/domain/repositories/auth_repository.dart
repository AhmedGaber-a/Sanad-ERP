import '../../../../core/error/failure.dart';
import '../entities/staff_session.dart';

abstract interface class AuthRepository {
  Future<Result<StaffSession>> login({
    required String email,
    required String password,
  });

  Future<StaffSession?> restoreSession();

  Future<void> logout();
}
