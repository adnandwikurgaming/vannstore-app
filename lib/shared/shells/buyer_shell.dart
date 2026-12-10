import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../features/cart/cart_provider.dart';

/// Bottom nav pembeli: Katalog · Keranjang · Pesanan · Profil.
/// Dipasang lewat `ShellRoute` di `core/router.dart`.
class BuyerShell extends StatelessWidget {
  const BuyerShell({super.key, required this.child});

  final Widget child;

  static const _tabs = ['/', '/cart', '/orders', '/profile'];

  int _indexOf(String location) {
    for (var i = _tabs.length - 1; i > 0; i--) {
      if (location.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final cartQty = context.watch<CartProvider>().totalQty;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexOf(location),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.roseSoft,
        onDestinationSelected: (i) => context.go(_tabs[i]),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartQty > 0,
              label: Text('$cartQty'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: 'Keranjang',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// TODO(Vania): buat AdminShell dengan pola yang sama, isinya
// Kategori (/admin/categories) · Produk (/admin/products) · Profil (/profile).
// Lalu bungkus route admin di router.dart dengan ShellRoute seperti pembeli.
