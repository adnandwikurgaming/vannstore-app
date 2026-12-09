import 'package:go_router/go_router.dart';

import '../dev/dev_menu_screen.dart';
import '../features/admin/admin_categories_screen.dart';
import '../features/admin/admin_products_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/catalog/product_detail_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/orders/my_orders_screen.dart';
import '../features/orders/order_detail_screen.dart';
import '../features/seller/presentation/seller_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => const DevMenuScreen(),
    ),
    GoRoute(
      path: '/catalog',
      builder: (_, _) => const CatalogScreen(),
    ),
    GoRoute(
      path: '/seller',
      builder: (_, _) => const SellerShell(),
    ),
    GoRoute(
      path: '/products/:id',
      builder: (_, state) => ProductDetailScreen(
        productId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/cart',
      builder: (_, _) => const CartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      builder: (_, _) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/orders',
      builder: (_, _) => const MyOrdersScreen(),
    ),
    GoRoute(
      path: '/orders/:id',
      builder: (_, state) => OrderDetailScreen(
        orderId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/admin/categories',
      builder: (_, _) => const AdminCategoriesScreen(),
    ),
    GoRoute(
      path: '/admin/products',
      builder: (_, _) => const AdminProductsScreen(),
    ),
  ],
);