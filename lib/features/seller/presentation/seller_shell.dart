import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../auth/data/auth_repository.dart';
import '../../cart/cart_provider.dart';
import 'seller_products_screen.dart';
import 'seller_orders_screen.dart';

class SellerShell extends StatelessWidget {
  const SellerShell({super.key});

  Future<void> _logout(BuildContext context) async {
    // Tampilkan dialog konfirmasi (opsional tapi disarankan)
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (!context.mounted) return;

    // Proses Logout
    final authRepo = context.read<AuthRepository>();
    final cart = context.read<CartProvider>();

    await authRepo.logout();
    cart.clear();

    if (context.mounted) {
      context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF6F3),
        title: const Text('Vann Store'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard Penjual',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Selamat datang di halaman pengelolaan toko Anda.'),
            const SizedBox(height: 24),

            // Kelola Produk
            _menu(
              icon: Icons.inventory_2_outlined,
              title: 'Kelola Produk',
              subtitle: 'Tambah dan perbarui produk toko',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SellerProductsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // Kelola Pesanan
            _menu(
              icon: Icons.receipt_long_outlined,
              title: 'Kelola Pesanan',
              subtitle: 'Lihat dan proses pesanan pembeli',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SellerOrdersScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, color: const Color(0xFF91485B), size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
