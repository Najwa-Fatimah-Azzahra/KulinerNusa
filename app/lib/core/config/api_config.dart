// Konfigurasi base URL API — dikirim via --dart-define saat flutter run / build.
// Contoh: flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
//
// Jangan hardcode URL di sini.

const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:3000/api/v1', // default emulator Android
);

