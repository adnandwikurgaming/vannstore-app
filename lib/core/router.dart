import 'package:go_router/go_router.dart';

import '../dev/dev_menu_screen.dart';
import '../features/admin/admin_categories_screen.dart';
import '../features/admin/admin_products_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/catalog/product_detail_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/orders/my_orders_screen.dart';
import '../features/orders/order_detail_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/seller/presentation/seller_shell.dart';
import '../shared/shells/buyer_shell.dart';
// IMPORT BARU UNTUK ADMIN SHELL:
import '../shared/shells/admin_shell.dart';

/// [initialLocation] ditentukan di `main.dart`: `/welcome` kalau belum login,
/// atau halaman awal sesuai role kalau token masih berlaku (auto-login).
GoRouter buildRouter({String initialLocation = '/welcome'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    // --- Auth (Vania) ---
    GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),

    // --- Pembeli: dibungkus BuyerShell supaya ada bottom nav ---
    ShellRoute(
      builder: (_, _, child) => BuyerShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const CatalogScreen()),
        GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
        GoRoute(path: '/orders', builder: (_, _) => const MyOrdersScreen()),
        GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      ],
    ),
    GoRoute(path: '/catalog', redirect: (_, _) => '/'),
    GoRoute(
      path: '/products/:id',
      builder: (_, state) => ProductDetailScreen(
        productId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
    GoRoute(
      path: '/orders/:id',
      builder: (_, state) =>
          OrderDetailScreen(orderId: int.parse(state.pathParameters['id']!)),
    ),

    // --- Penjual ---
    GoRoute(path: '/seller', builder: (_, _) => const SellerShell()),
    GoRoute(path: '/seller/products', builder: (_, _) => const SellerShell()),

    // --- Admin (DIBUNGKUS ADMIN SHELL) ---
    ShellRoute(
      builder: (_, _, child) => AdminShell(child: child),
      routes: [
        GoRoute(
          path: '/admin/categories',
          builder: (_, _) => const AdminCategoriesScreen(),
        ),
        GoRoute(
          path: '/admin/products',
          builder: (_, _) => const AdminProductsScreen(),
        ),
        // TAMBAHAN RUTE PROFIL ADMIN:
        GoRoute(
          path: '/admin/profile',
          builder: (_, _) => const ProfileScreen(),
        ),
      ],
    ),

    // --- Sementara ---
    GoRoute(path: '/dev', builder: (_, _) => const DevMenuScreen()),
  ],
);
