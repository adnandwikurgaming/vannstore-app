import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'seller_products_screen.dart';
import 'seller_orders_screen.dart';

class SellerShell extends StatelessWidget {
  const SellerShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF6F3),
        title: const Text('Vann Store'),
        actions: [
          // TODO(Vania): ganti dengan logout sungguhan, sama seperti di
          // ProfileScreen: AuthRepository.logout(), lalu context.go('/welcome').
          IconButton(
            onPressed: () => context.go('/'),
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
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Selamat datang di halaman pengelolaan toko Anda.',
            ),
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
                  MaterialPageRoute(
                    builder: (_) => const SellerOrdersScreen(),
                  ),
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
        leading: Icon(
          icon,
          color: const Color(0xFF91485B),
          size: 30,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}