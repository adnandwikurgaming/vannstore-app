/// Konfigurasi dari `--dart-define`.
///
/// Contoh: flutter run --dart-define=API_BASE_URL=http://localhost:8001/api/v1
class AppConfig {
  AppConfig._();

  static const _override = String.fromEnvironment('API_BASE_URL');

  /// Backend di VPS (Docker, /opt/vannstore). Dipakai semua platform.
  static const vpsApiUrl = 'http://43.173.48.210/api/v1';

  /// Default ke VPS. Untuk backend lokal:
  /// --dart-define=API_BASE_URL=http://localhost:8000/api/v1 (Chrome)
  /// --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1 (emulator Android)
  static String get apiBaseUrl => _override.isNotEmpty ? _override : vpsApiUrl;

  /// SEMENTARA sampai login (fe-auth) di-merge. Tidak wajib: pakai tombol masuk cepat di menu dev.
  static const devToken = String.fromEnvironment('DEV_TOKEN');
}
