import 'package:flutter/foundation.dart';

/// Konfigurasi dari `--dart-define`.
///
/// Contoh: flutter run --dart-define=API_BASE_URL=http://localhost:8001/api/v1
class AppConfig {
  AppConfig._();

  static const _override = String.fromEnvironment('API_BASE_URL');

  /// Chrome/web: localhost. Emulator Android: 10.0.2.2 = localhost laptop.
  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;
    return kIsWeb ? 'http://localhost:8000/api/v1' : 'http://10.0.2.2:8000/api/v1';
  }

  /// SEMENTARA sampai login (fe-auth) di-merge. Tidak wajib: pakai tombol masuk cepat di menu dev.
  static const devToken = String.fromEnvironment('DEV_TOKEN');
}
