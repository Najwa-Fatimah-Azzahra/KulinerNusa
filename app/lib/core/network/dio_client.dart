import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';

/// Singleton Dio yang dikonfigurasi untuk KulinerNusa API.
/// Base URL diambil dari --dart-define (kApiBaseUrl).
Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: kApiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // Log request/response di mode debug (hapus di produksi)
  assert(() {
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (o) => debugPrint('[DIO] $o'),
    ));
    return true;
  }());

  return dio;
}

