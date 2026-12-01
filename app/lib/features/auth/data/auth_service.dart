import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';

/// Hasil register / login: user + kedua token.
class AuthTokens {
  final UserModel user;
  final String accessToken;
  final String refreshToken;
  const AuthTokens({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });
}

/// Semua panggilan REST untuk auth.
class AuthService {
  final Dio _dio = ApiClient.instance.dio;

  Future<AuthTokens> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    return _parseTokens(res.data as Map<String, dynamic>);
  }

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return _parseTokens(res.data as Map<String, dynamic>);
  }

  Future<UserModel> getMe() async {
    final res = await _dio.get('/auth/me');
    final data =
        (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
  }

  AuthTokens _parseTokens(Map<String, dynamic> body) {
    final data = body['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final access = data['accessToken'] as String;
    final refresh = data['refreshToken'] as String;
    return AuthTokens(user: user, accessToken: access, refreshToken: refresh);
  }
}
