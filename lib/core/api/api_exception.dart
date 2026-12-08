import 'package:dio/dio.dart';

/// Galat API dengan bentuk `{"message": "...", "errors": {"field": ["..."]}}`.
class ApiException implements Exception {
  ApiException({required this.message, this.statusCode, this.errors = const {}});

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  bool get isUnauthorized => statusCode == 401;
  bool get isConflict => statusCode == 409;
  bool get isValidation => statusCode == 422;

  /// Pesan pertama untuk satu field, mis. `fieldError('shipping_address')`.
  String? fieldError(String key) {
    final list = errors[key];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    if (res == null) {
      return ApiException(
        message: 'Tidak bisa terhubung ke server. Cek koneksi dan alamat API.',
      );
    }
    final body = res.data;
    var message = 'Terjadi kesalahan (${res.statusCode}).';
    final errors = <String, List<String>>{};
    if (body is Map) {
      if (body['message'] is String) message = body['message'] as String;
      final raw = body['errors'];
      if (raw is Map) {
        raw.forEach((k, v) {
          errors[k.toString()] =
              v is List ? v.map((x) => x.toString()).toList() : [v.toString()];
        });
      }
    }
    if (res.statusCode == 401) message = 'Sesi habis, silakan masuk lagi.';
    if (res.statusCode == 429) message = 'Terlalu banyak permintaan, coba lagi sebentar.';
    return ApiException(message: message, statusCode: res.statusCode, errors: errors);
  }

  @override
  String toString() => message;
}
