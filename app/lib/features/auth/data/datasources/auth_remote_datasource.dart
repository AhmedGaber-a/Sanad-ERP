import '../../../../core/config/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/session_model.dart';

abstract interface class AuthRemoteDatasource {
  Future<SessionModel> login({
    required String email,
    required String password,
  });
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  const AuthRemoteDatasourceImpl(this._client);

  final DioClient _client;

  @override
  Future<SessionModel> login({
    required String email,
    required String password,
  }) async {
    final json = await _client.postMap(
      AppConstants.loginPath,
      data: <String, dynamic>{
        'email': email,
        'password': password,
      },
      isLogin: true,
    );
    return SessionModel.fromJson(json);
  }
}
