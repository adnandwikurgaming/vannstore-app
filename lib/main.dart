import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/router.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';

import 'features/admin/admin_repository.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/catalog/catalog_repository.dart';
import 'features/cart/cart_provider.dart';
import 'features/orders/orders_repository.dart';
import 'features/seller/data/seller_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id');

  final tokenStorage = TokenStorage();
  final api = ApiClient(tokenStorage: tokenStorage);

  final cart = CartProvider();
  await cart.load();

  // Auto-login: kalau token tersimpan masih berlaku, langsung ke halaman role.
  final auth = AuthRepository(api, tokenStorage);
  final user = await auth.restoreSession();
  final router = buildRouter(initialLocation: user?.homeRoute ?? '/welcome');

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: tokenStorage),
        Provider.value(value: api),
        Provider.value(value: auth),

        Provider(
          create: (_) => OrdersRepository(api),
        ),

        Provider(
          create: (_) => AdminRepository(api),
        ),

        Provider(
          create: (_) => CatalogRepository(api),
        ),

        Provider(
          create: (_) => SellerRepository(api),
        ),

        ChangeNotifierProvider.value(
          value: cart,
        ),
      ],
      child: VannStoreApp(router: router),
    ),
  );
}

class VannStoreApp extends StatelessWidget {
  const VannStoreApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vann Store',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
    );
  }
}