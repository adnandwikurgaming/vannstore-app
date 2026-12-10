import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/vs_button.dart';
import '../auth/data/auth_repository.dart';
import '../cart/cart_provider.dart';
import '../../core/theme/app_text.dart';

/// Halaman Profil, dipakai semua role.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<CurrentUser> _future;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _future = context.read<AuthRepository>().me();
  }

  Future<void> _logout() async {
    // 1. Tampilkan dialog konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Konfirmasi', style: TextStyle(color: AppColors.ink)),
        content: const Text(
          'Yakin ingin keluar?',
          style: TextStyle(color: AppColors.ink2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.rose),
            ),
          ),
        ],
      ),
    );

    // Jika user memilih Batal atau menutup dialog
    if (confirm != true) return;

    // 2. Cek mounted setelah await dialog
    if (!mounted) return;

    // 3. Proses Logout
    setState(() => _loggingOut = true);

    final cart = context.read<CartProvider>();
    final authRepo = context
        .read<AuthRepository>(); // Simpan context sebelum async

    await authRepo.logout();

    // 4. Cek mounted lagi setelah await API logout
    if (!mounted) return;

    cart.clear();
    context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<CurrentUser>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(
              message: snap.error.toString(),
              onRetry: () =>
                  setState(() => _future = context.read<AuthRepository>().me()),
            );
          }

          final user = snap.data!;
          // Ambil inisial nama (contoh: "Andi" jadi "A")
          final initial = user.name.isNotEmpty
              ? user.name[0].toUpperCase()
              : '?';
          // Format Role (contoh: "pembeli" jadi "Pembeli")
          final roleText = user.role.isNotEmpty
              ? user.role[0].toUpperCase() + user.role.substring(1)
              : '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // AVATAR INISIAL
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.roseSoft,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: AppText.sizeHero,
                      fontWeight: FontWeight.bold,
                      color: AppColors.rose,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // NAMA & EMAIL
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: AppText.sizeTitle,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(color: AppColors.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // KARTU INFO
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow('Peran', roleText),
                      const Divider(color: AppColors.line),
                      _buildInfoRow('No. HP', user.phone ?? '-'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // TOMBOL KELUAR
                VsButton(
                  label: 'Keluar',
                  loading: _loggingOut,
                  onPressed: _loggingOut ? null : _logout,
                  variant: VsButtonVariant.secondary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper widget untuk baris info di dalam kartu
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
