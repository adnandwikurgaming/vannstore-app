import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/vs_button.dart';
import '../auth/data/auth_repository.dart';
import '../cart/cart_provider.dart';

/// Halaman Profil, dipakai semua role.
///
/// Sudah jalan: ambil data akun dari `GET /user` dan tombol logout.
/// TODO(Vania): rapikan tampilan sesuai Figma (avatar inisial, kartu info,
/// label role yang lebih jelas), dan tambahkan konfirmasi sebelum logout.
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
    setState(() => _loggingOut = true);
    final cart = context.read<CartProvider>();
    await context.read<AuthRepository>().logout();
    cart.clear();
    if (mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Profil')),
      body: FutureBuilder<CurrentUser>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(
              message: snap.error.toString(),
              onRetry: () => setState(
                () => _future = context.read<AuthRepository>().me(),
              ),
            );
          }
          final user = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // TODO(Vania): ganti blok ini dengan desain profil dari Figma.
              ListTile(title: const Text('Nama'), subtitle: Text(user.name)),
              ListTile(title: const Text('Email'), subtitle: Text(user.email)),
              ListTile(title: const Text('Role'), subtitle: Text(user.role)),
              if (user.phone != null)
                ListTile(title: const Text('No. HP'), subtitle: Text(user.phone!)),
              const SizedBox(height: 24),
              VsButton(
                label: 'Keluar',
                loading: _loggingOut,
                onPressed: _loggingOut ? null : _logout,
                variant: VsButtonVariant.secondary,
              ),
            ],
          );
        },
      ),
    );
  }
}
