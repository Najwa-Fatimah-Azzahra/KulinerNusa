import 'package:dio/dio.dart';
import 'config.dart';
import 'token_storage.dart';

/// Singleton Dio yang sudah dikonfigurasi:
/// - Base URL dari --dart-define
/// - Header Authorization: Bearer <token> otomatis
/// - Auto-refresh saat 401, lalu retry request asli
/// - Jika refresh gagal → hapus token (force logout)
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  late final Dio _dio = _build();

  Dio get dio => _dio;

  Dio _build() {
    final dio = Dio(BaseOptions(
      baseUrl: kApiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(_AuthInterceptor(dio));
    return dio;
  }
}

class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  // Flag agar loop refresh tidak terjadi
  bool _isRefreshing = false;

  _AuthInterceptor(this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Endpoint auth tidak perlu token
    if (_isAuthEndpoint(options.path)) {
      return handler.next(options);
    }

    final token = await TokenStorage.instance.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;

    // Hanya tangani 401 bukan dari endpoint auth/refresh itu sendiri
    if (statusCode == 401 &&
        !_isRefreshing &&
        !_isAuthEndpoint(err.requestOptions.path)) {
      _isRefreshing = true;

      try {
        final newAccess = await _doRefresh();
        _isRefreshing = false;

        if (newAccess == null) {
          // Refresh gagal → paksa logout
          await TokenStorage.instance.clearTokens();
          return handler.next(err);
        }

        // Simpan token baru & ulangi request asli
        await TokenStorage.instance.saveAccessToken(newAccess);
        final retried = await _retry(err.requestOptions, newAccess);
        return handler.resolve(retried);
      } catch (_) {
        _isRefreshing = false;
        await TokenStorage.instance.clearTokens();
        return handler.next(err);
      }
    }

    handler.next(err);
  }

  /// Panggil POST /auth/refresh, kembalikan access token baru atau null.
  Future<String?> _doRefresh() async {
    final refreshToken = await TokenStorage.instance.getRefreshToken();
    if (refreshToken == null) return null;

    try {
      // Gunakan Dio bersih agar tidak memicu interceptor ini lagi
      final plain = Dio(BaseOptions(baseUrl: kApiBaseUrl));
      final res = await plain.post('/auth/refresh', data: {'refreshToken': refreshToken});
      final data = res.data as Map<String, dynamic>;
      final tokens = data['data'] as Map<String, dynamic>;

      // Simpan kedua token (server mengembalikan pair baru)
      await TokenStorage.instance.saveTokens(
        accessToken:  tokens['accessToken']  as String,
        refreshToken: tokens['refreshToken'] as String,
      );
      return tokens['accessToken'] as String;
    } catch (_) {
      return null;
    }
  }

  /// Ulangi request asli dengan token baru.
  Future<Response<dynamic>> _retry(RequestOptions req, String token) {
    final opts = Options(
      method:  req.method,
      headers: {...req.headers, 'Authorization': 'Bearer $token'},
    );
    return _dio.request<dynamic>(
      req.path,
      data:        req.data,
      queryParameters: req.queryParameters,
      options:     opts,
    );
  }

  bool _isAuthEndpoint(String path) =>
      path.contains('/auth/login') ||
      path.contains('/auth/register') ||
      path.contains('/auth/refresh') ||
      path.contains('/auth/logout');
}

