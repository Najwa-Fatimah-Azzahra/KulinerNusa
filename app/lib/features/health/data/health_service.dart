import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:dio/dio.dart';
import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';

// ── Model ──────────────────────────────────────────────────────────

enum HealthStatus { loading, ok, error }

class HealthResult {
  final HealthStatus status;
  final String? serverTime;
  final String? version;
  final String? errorMessage;

  const HealthResult({
    required this.status,
    this.serverTime,
    this.version,
    this.errorMessage,
  });
}

// ── Service ────────────────────────────────────────────────────────

class HealthService {
  final Dio _dio = createDio();

  Future<HealthResult> check() async {
    try {
      final response = await _dio.get('/health');
      final data = response.data as Map<String, dynamic>;
      final inner = data['data'] as Map<String, dynamic>? ?? {};
      return HealthResult(
        status: HealthStatus.ok,
        serverTime: inner['timestamp'] as String?,
        version: inner['version'] as String?,
      );
    } on DioException catch (e) {
      debugPrint('[Health] DioException: ${e.message}');
      return HealthResult(
        status: HealthStatus.error,
        errorMessage: _friendlyError(e),
       );
    } catch (e) {
      return const HealthResult(
        status: HealthStatus.error,
        errorMessage: 'Terjadi kesalahan tidak terduga.',
      );
    }
  }

  String _friendlyError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi timeout. Pastikan backend berjalan.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server.\nURL: $kApiBaseUrl';
      default:
        return e.message ?? 'Koneksi gagal.';
    }
  }
}

