import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/auth_interceptor.dart';
import '../../domain/entities/staff_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.errorMessage,
  });

  const AuthState.initial() : this(status: AuthStatus.initial);

  const AuthState.loading() : this(status: AuthStatus.loading);

  const AuthState.authenticated(StaffSession session)
      : this(status: AuthStatus.authenticated, session: session);

  const AuthState.unauthenticated({String? errorMessage})
      : this(status: AuthStatus.unauthenticated, errorMessage: errorMessage);

  final AuthStatus status;
  final StaffSession? session;
  final String? errorMessage;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && session != null;
}

final sessionInvalidatorProvider = Provider<SessionInvalidator>((ref) {
  final invalidator = SessionInvalidator();
  ref.onDispose(invalidator.dispose);
  return invalidator;
});

/// Overridden at app root (`app.dart`) so presentation never imports `data`.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('authRepositoryProvider must be overridden'),
);

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    authRepository: ref.watch(authRepositoryProvider),
    loginUseCase: ref.watch(loginUseCaseProvider),
    sessionInvalidator: ref.watch(sessionInvalidatorProvider),
  );
});

class AuthController extends StateNotifier<AuthState> {
  AuthController({
    required AuthRepository authRepository,
    required LoginUseCase loginUseCase,
    required SessionInvalidator sessionInvalidator,
  })  : _authRepository = authRepository,
        _loginUseCase = loginUseCase,
        _sessionInvalidator = sessionInvalidator,
        super(const AuthState.initial()) {
    _sessionInvalidator.addListener(_onSessionExpired);
    restoreSession();
  }

  final AuthRepository _authRepository;
  final LoginUseCase _loginUseCase;
  final SessionInvalidator _sessionInvalidator;

  void _onSessionExpired() {
    if (state.isAuthenticated) {
      state = const AuthState.unauthenticated(
        errorMessage: 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى',
      );
    }
  }

  Future<void> restoreSession() async {
    final session = await _authRepository.restoreSession();
    if (!mounted) return;
    if (session != null) {
      state = AuthState.authenticated(session);
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    final result = await _loginUseCase(email: email, password: password);
    if (!mounted) return false;
    return result.when(
      success: (session) {
        state = AuthState.authenticated(session);
        return true;
      },
      failure: (failure) {
        state = AuthState.unauthenticated(errorMessage: failure.message);
        return false;
      },
    );
  }

  Future<void> logout() async {
    await _authRepository.logout();
    if (!mounted) return;
    state = const AuthState.unauthenticated();
  }

  @override
  void dispose() {
    _sessionInvalidator.removeListener(_onSessionExpired);
    super.dispose();
  }
}
