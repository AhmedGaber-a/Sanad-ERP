import 'dart:convert';

import '../../../../core/error/failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/storage/secure_token_store.dart';
import '../../domain/entities/staff_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDatasource remoteDatasource,
    required SecureTokenStore tokenStore,
  })  : _remoteDatasource = remoteDatasource,
        _tokenStore = tokenStore;

  final AuthRemoteDatasource _remoteDatasource;
  final SecureTokenStore _tokenStore;

  @override
  Future<Result<StaffSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remoteDatasource.login(
        email: email,
        password: password,
      );
      await _tokenStore.saveToken(model.token);
      return Success(model.toEntity());
    } catch (error) {
      return Err(ErrorMapper.toFailure(error));
    }
  }

  @override
  Future<StaffSession?> restoreSession() async {
    final token = await _tokenStore.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    final claims = _decodeJwtPayload(token);
    if (claims != null) {
      final exp = claims['exp'];
      if (exp is int) {
        final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        if (DateTime.now().isAfter(expiry)) {
          await _tokenStore.clearToken();
          return null;
        }
      }
    }
    final role = (claims?['role'] as String? ?? 'STAFF').trim();
    return StaffSession(
      token: token,
      role: role,
      email: '',
    );
  }

  @override
  Future<void> logout() async {
    await _tokenStore.clearToken();
  }

  Map<String, dynamic>? _decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      return null;
    }
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(decoded);
      if (payload is Map<String, dynamic>) {
        return payload;
      }
      if (payload is Map) {
        return Map<String, dynamic>.from(payload);
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
