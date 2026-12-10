import '../../../core/api/api_client.dart';
import '../../../core/storage/token_storage.dart';

/// Data akun yang sedang login (dari `GET /user`).
class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
  });

  final int id;
  final String name;
  final String email;

  /// `pembeli` | `penjual` | `admin`
  final String role;
  final String? phone;

  factory CurrentUser.fromJson(Map<String, dynamic> j) => CurrentUser(
        id: j['id'] as int,
        name: j['name'] as String,
        email: (j['email'] ?? '') as String,
        role: j['role'] as String,
        phone: j['phone'] as String?,
      );

  /// Halaman awal sesuai role, dipakai setelah login dan saat auto-login.
  String get homeRoute => switch (role) {
        'penjual' => '/seller',
        'admin' => '/admin/products',
        _ => '/',
      };
}

class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  Future<CurrentUser> me() async {
    final res = await _api.get('/user');
    final data = (res as Map)['data'] ?? res;
    return CurrentUser.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Dipanggil saat app dibuka. Mengembalikan null kalau belum login
  /// atau tokennya sudah tidak berlaku (token lama langsung dihapus).
  Future<CurrentUser?> restoreSession() async {
    if (await _tokens.read() == null) return null;
    try {
      return await me();
    } catch (_) {
      await _tokens.clear();
      return null;
    }
  }

  /// Hapus token di server dan di perangkat. Token lokal tetap dihapus
  /// walaupun request ke server gagal (misalnya sedang offline).
  Future<void> logout() async {
    try {
      await _api.post('/logout');
    } catch (_) {
      // abaikan
    } finally {
      await _tokens.clear();
    }
  }
}
