import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores ONLY the authentication token in platform secure storage.
/// Role, email, and domain entities stay strictly in memory.
class SecureTokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'sanad_erp_auth_token';

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> readToken() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.trim().isEmpty) {
      return null;
    }
    return token.trim();
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
