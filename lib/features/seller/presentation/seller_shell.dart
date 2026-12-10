import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_repository.dart';
import '../../cart/cart_provider.dart';
import 'seller_orders_screen.dart';
import 'seller_products_screen.dart';
import 'seller_summary_screen.dart';

class SellerShell extends StatelessWidget {
  const SellerShell({super.key});

  Future<void> _logout(BuildContext context) async {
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
    final uri = GoRouterState.of(context).uri;

    final selectedIndex = uri.queryParameters['tab'] == 'orders'
        ? 2
        : uri.path == '/seller/products'
        ? 1
        : 0;

    final title = switch (selectedIndex) {
      1 => 'Kelola Produk',
      2 => 'Kelola Pesanan',
      _ => 'Ringkasan Toko',
    };

    final Widget screen = switch (selectedIndex) {
      1 => const SellerProductsScreen(showAppBar: false),
      2 => const SellerOrdersScreen(showAppBar: false),
      _ => const SellerSummaryScreen(showAppBar: false),
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(title),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: screen,
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.roseSoft,
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? AppColors.rose : AppColors.ink2,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? AppColors.rose : AppColors.ink2,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            if (index == 1) {
              context.go('/seller/products');
            } else if (index == 2) {
              context.go('/seller?tab=orders');
            } else {
              context.go('/seller');
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard),
              label: 'Ringkasan',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Produk',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Pesanan',
            ),
          ],
        ),
      ),
    );
  }
}
