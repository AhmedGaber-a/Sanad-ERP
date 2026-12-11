import 'package:dio/dio.dart';

import '../config/app_constants.dart';
import '../config/env.dart';
import '../error/app_exception.dart';
import '../storage/secure_token_store.dart';
import 'auth_interceptor.dart';
import 'error_mapper.dart';

/// Configures and wraps the single [Dio] HTTP client for the website API.
class DioClient {
  DioClient({
    required SecureTokenStore tokenStore,
    required void Function() onUnauthorized,
    String? baseUrl,
    Dio? dio,
  })  : _baseUrl = baseUrl ?? Env.apiBaseUrl,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? Env.apiBaseUrl,
                connectTimeout: AppConstants.connectTimeout,
                receiveTimeout: AppConstants.receiveTimeout,
                sendTimeout: AppConstants.sendTimeout,
                headers: const <String, String>{
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
                responseType: ResponseType.json,
              ),
            ) {
    if (dio == null) {
      _dio.interceptors.add(
        AuthInterceptor(
          tokenStore: tokenStore,
          onUnauthorized: onUnauthorized,
        ),
      );
    }
  }

  final Dio _dio;
  final String _baseUrl;

  void _ensureConfigured() {
    if (_baseUrl.isEmpty) {
      throw const NetworkException(
        'عنوان السيرفر غير مهيأ. مرّر API_BASE_URL عند التشغيل.',
      );
    }
  }

  Future<Map<String, dynamic>> getMap(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    _ensureConfigured();
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return ErrorMapper.ensureJsonMap(response);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> postMap(
    String path, {
    Map<String, dynamic>? data,
    bool isLogin = false,
  }) async {
    _ensureConfigured();
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
      );
      return ErrorMapper.ensureJsonMap(response);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e, isLogin: isLogin);
    }
  }

  Future<Map<String, dynamic>> patchMap(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    _ensureConfigured();
    try {
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
      );
      return ErrorMapper.ensureJsonMap(response);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  /// Extracts `{ "item": { ... } }` returned by v2 mutations, or returns the
  /// map itself when the endpoint returns a bare object.
  Map<String, dynamic> unwrapItem(Map<String, dynamic> envelope) {
    final item = envelope['item'];
    if (item is Map<String, dynamic>) {
      return item;
    }
    if (item is Map) {
      return Map<String, dynamic>.from(item);
    }
    return envelope;
  }
}
