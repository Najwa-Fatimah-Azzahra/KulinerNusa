import 'package:dio/dio.dart';

/// Base exception untuk error aplikasi KulinerNusa.
class AppException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  const AppException(this.message, {this.code, this.statusCode});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.statusCode});
}

class AuthException extends AppException {
  const AuthException(super.message, {super.code = 'UNAUTHORIZED', super.statusCode = 401});
}

/// Ekstrak pesan error yang ramah pengguna dari DioException atau Exception umum.
String extractErrorMessage(Object error, {String fallback = 'Terjadi kesalahan. Coba lagi.'}) {
  if (error is AppException) return error.message;
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['error'] is Map && data['error']['message'] != null) {
      return data['error']['message'].toString();
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi timeout. Periksa jaringan Anda.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke server.';
    }
    return error.message ?? fallback;
  }
  return fallback;
}
