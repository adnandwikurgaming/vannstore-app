import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/config.dart';
import '../core/storage/token_storage.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../features/cart/cart_provider.dart';
import '../models/product.dart';
import '../models/seller.dart';

/// Menu developer sementara untuk pengujian aplikasi.
class DevMenuScreen extends StatelessWidget {
  const DevMenuScreen({super.key});

  static const _rina = Seller(
    id: 2,
    name: 'Rina Rahayu',
    storeName: 'Rajut Rina',
  );

  static const _bagas = Seller(
    id: 3,
    name: 'Bagas Pratama',
    storeName: 'Kayu Bagas Workshop',
  );

  static const seedProducts = [
    Product(
      id: 1,
      name: 'Tas Rajut Totebag',
      price: 185000,
      stock: 8,
      seller: _rina,
    ),
    Product(
      id: 2,
      name: 'Syal Rajut Wol',
      price: 95000,
      stock: 15,
      seller: _rina,
    ),
    Product(
      id: 5,
      name: 'Gelang Manik Etnik',
      price: 45000,
      stock: 1,
      seller: _rina,
    ),
    Product(
      id: 6,
      name: 'Talenan Kayu Jati',
      price: 110000,
      stock: 10,
      seller: _bagas,
    ),
    Product(
      id: 10,
      name: 'Lukisan Kanvas Sawah',
      price: 450000,
      stock: 2,
      seller: _bagas,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Vann Store · Dev')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.goldSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'API: ${AppConfig.apiBaseUrl}\n'
              'DEV_TOKEN: ${AppConfig.devToken.isEmpty ? 'BELUM DIISI' : 'terisi'}',
              style: AppText.caption.copyWith(
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Masuk cepat (password: password)',
            style: AppText.heading,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _loginButton(
                context,
                'Pembeli (Andi)',
                'andi@vannstore.test',
              ),
              _loginButton(
                context,
                'Admin',
                'admin@vannstore.test',
              ),
              _loginButton(
                context,
                'Penjual (Rina)',
                'rina@vannstore.test',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Isi keranjang (produk seeder)',
            style: AppText.heading,
          ),
          const SizedBox(height: 8),
          for (final p in seedProducts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(p.name),
              subtitle: Text(
                '${p.seller!.displayName} · stok ${p.stock}',
              ),
              trailing: Text('${cart.qtyOf(p.id)} di keranjang'),
              onTap: () {
                final added = cart.add(p);

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        added > 0 ? '${p.name} +1' : 'Stok maksimal',
                      ),
                    ),
                  );
              },
            ),
          const Divider(height: 32),
          Text('Layar Adnan', style: AppText.heading),
          _link(context, '08 · Keranjang', '/cart'),
          _link(context, '09 · Checkout', '/checkout'),
          _link(context, '10 · Pesanan Saya', '/orders'),
          _link(context, 'A1 · Kelola Kategori', '/admin/categories'),
          _link(context, 'A2/A3 · Moderasi Produk', '/admin/products'),
        ],
      ),
    );
  }

  Widget _loginButton(
    BuildContext context,
    String label,
    String email,
  ) {
    return OutlinedButton(
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final api = context.read<ApiClient>();
        final tokens = context.read<TokenStorage>();

        try {
          await tokens.clear();

          final res = await api.post(
            '/login',
            data: {
              'email': email,
              'password': 'password',
            },
          );

          final data = (res as Map)['data'] as Map;

          await tokens.write(data['token'] as String);

          final user = data['user'] as Map;
          final role = user['role'] as String;

          if (!context.mounted) return;

          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  'Masuk sebagai ${user['name']} ($role)',
                ),
              ),
            );

          switch (role) {
            case 'pembeli':
              context.go('/catalog');
              break;

            case 'penjual':
              context.go('/seller');
              break;

            case 'admin':
              context.go('/admin/categories');
              break;

            default:
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    'Role $role belum memiliki halaman tujuan.',
                  ),
                ),
              );
          }
        } on ApiException catch (e) {
          messenger.showSnackBar(
            SnackBar(content: Text(e.message)),
          );
        }
      },
      child: Text(label),
    );
  }

  Widget _link(
    BuildContext context,
    String label,
    String path,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(path),
    );
  }
}