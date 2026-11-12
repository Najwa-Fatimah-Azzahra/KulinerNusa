import 'package:flutter/foundation.dart';

// Konfigurasi base URL API — otomatis mendeteksi platform jika tidak di-override via --dart-define.
// Contoh override: flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1

String _getDefaultBaseUrl() {
  const envUrl = String.fromEnvironment('API_BASE_URL');
  if (envUrl.isNotEmpty) return envUrl;

  // Web browser atau desktop: langsung ke localhost
  if (kIsWeb) {
    return 'http://localhost:3000/api/v1';
  }
  // Android Emulator: 10.0.2.2 adalah localhost mesin host
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'http://10.0.2.2:3000/api/v1';
    default:
      return 'http://localhost:3000/api/v1';
  }
}

final String kApiBaseUrl = _getDefaultBaseUrl();
