import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_constants.dart';
import '../storage/secure_token_store.dart';

/// Broadcasts unauthorized (401) session invalidation events to presentation state.
class SessionInvalidator extends ChangeNotifier {
  void notifyExpired() => notifyListeners();
}

/// Attaches the stored Bearer token to every authenticated API request and
/// clears the session when the server responds with HTTP 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureTokenStore tokenStore,
    required void Function() onUnauthorized,
  })  : _tokenStore = tokenStore,
        _onUnauthorized = onUnauthorized;

  final SecureTokenStore _tokenStore;
  final void Function() _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path != AppConstants.loginPath) {
      final token = await _tokenStore.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    if (statusCode == 401 && path != AppConstants.loginPath) {
      await _tokenStore.clearToken();
      _onUnauthorized();
    }
    handler.next(err);
  }
}
