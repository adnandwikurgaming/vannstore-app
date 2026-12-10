import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/product.dart';
import '../cart/cart_provider.dart';
import 'catalog_repository.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final int productId;

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  bool _isLoading = true;
  String? _errorMessage;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProduct();
    });
  }

  Future<void> _loadProduct() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repository = context.read<CatalogRepository>();
      final result =
          await repository.productDetail(widget.productId);

      if (!mounted) return;

      setState(() {
        _product = result;
        _isLoading = false;
        _quantity = 1;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _addToCart() {
    final product = _product;
    if (product == null) return;

    final cart = context.read<CartProvider>();
    final added = cart.add(product, qty: _quantity);

    if (!mounted) return;

    if (added > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$added ${product.name} berhasil ditambahkan ke keranjang.',
          ),
          backgroundColor: AppColors.roseDeep,
          action: SnackBarAction(
            label: 'Lihat',
            textColor: Colors.white,
            onPressed: () {
              context.go('/cart');
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Stok produk habis atau jumlah sudah mencapai batas stok.',
          ),
        ),
      );
    }
  }

  IconData _categoryIcon(String? categoryName) {
    final name = (categoryName ?? '').toLowerCase();

    if (name.contains('rajut')) {
      return Icons.shopping_bag_outlined;
    } else if (name.contains('anyaman')) {
      return Icons.grid_view_rounded;
    } else if (name.contains('kayu')) {
      return Icons.chair_outlined;
    } else if (name.contains('perhiasan')) {
      return Icons.diamond_outlined;
    } else if (name.contains('lukisan')) {
      return Icons.palette_outlined;
    }

    return Icons.auto_awesome_outlined;
  }

  Widget _buildProductVisual(Product product) {
    if (product.photoUrl != null &&
        product.photoUrl!.isNotEmpty) {
      return Image.network(
        product.photoUrl!,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(product);
        },
      );
    }

    return _buildPlaceholder(product);
  }

  Widget _buildPlaceholder(Product product) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8EDE7),
            Color(0xFFEED9D2),
            Color(0xFFF5E5DF),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            top: 24,
            right: 24,
            child: Icon(
              Icons.favorite,
              size: 28,
              color: Color(0x55B8757D),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _categoryIcon(product.category?.name),
                  size: 55,
                  color: AppColors.roseDeep,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'HANDMADE WITH LOVE',
                style: AppText.caption.copyWith(
                  color: AppColors.roseDeep,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(
          'Detail Produk',
          style: AppText.heading,
        ),
        actions: [
          IconButton(
            onPressed: () => context.go('/cart'),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? _buildError()
              : _product == null
                  ? const Center(
                      child: Text('Produk tidak ditemukan.'),
                    )
                  : _buildContent(_product!),
    );
  }

  Widget _buildContent(Product product) {
    final isAvailable = product.stock > 0 && product.isAvailable;
    final maxQuantity = product.stock;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _buildProductVisual(product),
                  ),
                ),

                const SizedBox(height: 24),

                if (product.category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category!.name,
                      style: AppText.caption.copyWith(
                        color: AppColors.roseDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                Text(
                  product.name,
                  style: AppText.display,
                ),

                const SizedBox(height: 10),

                Text(
                  rupiah(product.price),
                  style: AppText.price.copyWith(
                    fontSize: AppText.sizeTitle,
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        color: AppColors.rose,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dijual oleh',
                              style: AppText.caption,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              product.seller?.displayName ??
                                  'Toko VannStore',
                              style: AppText.label,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Deskripsi Produk',
                  style: AppText.heading,
                ),

                const SizedBox(height: 10),

                Text(
                  product.description?.isNotEmpty == true
                      ? product.description!
                      : 'Belum ada deskripsi untuk produk ini.',
                  style: AppText.bodyMuted.copyWith(
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Text(
                      'Ketersediaan',
                      style: AppText.heading,
                    ),
                    const Spacer(),
                    Text(
                      isAvailable
                          ? 'Tersedia (${product.stock})'
                          : 'Stok habis',
                      style: AppText.label.copyWith(
                        color: isAvailable
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),

                if (isAvailable) ...[
                  const SizedBox(height: 22),
                  Text(
                    'Jumlah',
                    style: AppText.heading,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _quantityButton(
                        icon: Icons.remove,
                        enabled: _quantity > 1,
                        onPressed: () {
                          setState(() {
                            _quantity--;
                          });
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                        ),
                        child: Text(
                          '$_quantity',
                          style: AppText.heading.copyWith(
                            fontSize: AppText.sizeHeading,
                          ),
                        ),
                      ),
                      _quantityButton(
                        icon: Icons.add,
                        enabled: _quantity < maxQuantity,
                        onPressed: () {
                          setState(() {
                            _quantity++;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),

        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.line),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isAvailable ? _addToCart : null,
                icon: const Icon(Icons.shopping_bag_outlined),
                label: Text(
                  isAvailable
                      ? 'Tambah ke Keranjang'
                      : 'Stok habis',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.roseDeep,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.line,
                  disabledForegroundColor: AppColors.muted,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.goldSoft
              : AppColors.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? AppColors.roseDeep
              : AppColors.muted,
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_outlined,
              size: 44,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat produk.',
              style: AppText.heading,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? '',
              style: AppText.caption.copyWith(
                color: AppColors.muted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProduct,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}