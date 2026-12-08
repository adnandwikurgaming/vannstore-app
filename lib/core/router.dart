import 'package:go_router/go_router.dart';

import '../dev/dev_menu_screen.dart';
import '../features/admin/admin_categories_screen.dart';
import '../features/admin/admin_products_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/orders/my_orders_screen.dart';
import '../features/orders/order_detail_screen.dart';
import '../features/seller/presentation/screens/seller_shell.dart';

/// Vania menambahkan route auth + redirect per role di sini.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const DevMenuScreen()),
    GoRoute(
      path: '/seller',
      builder: (_, _) => const SellerShell(),
    ),
    GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
    GoRoute(path: '/orders', builder: (_, _) => const MyOrdersScreen()),
    GoRoute(
      path: '/orders/:id',
      builder: (_, state) => OrderDetailScreen(orderId: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(path: '/admin/categories', builder: (_, _) => const AdminCategoriesScreen()),
    GoRoute(path: '/admin/products', builder: (_, _) => const AdminProductsScreen()),
  ],
);
