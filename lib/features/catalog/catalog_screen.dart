import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/category.dart';
import '../../shared/widgets/blob_background.dart';
import '../auth/data/auth_repository.dart';
import '../../models/product.dart';
import 'catalog_repository.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  List<Product> _products = [];
  List<Category> _categories = [];

  int? _selectedCategoryId;
  bool _isLoading = true;
  String _userName = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserName();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCatalog();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repository = context.read<CatalogRepository>();

      final productResult = await repository.products(
        q: _searchController.text.trim(),
        categoryId: _selectedCategoryId,
      );

      final categoryResult = await repository.categories();

      if (!mounted) return;

      setState(() {
        _products = productResult.items;
        _categories = categoryResult;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _searchProducts(String value) async {
    await _loadCatalog();
  }

  String _formatPrice(int price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadCatalog,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1200,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;

                  final crossAxisCount = width >= 1000
                      ? 4
                      : width >= 700
                          ? 3
                          : 2;

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            const SizedBox(height: 12),

                            // Sapaan (Figma 05 · Beranda)
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.roseSoft,
                                  child: Text(
                                    _userName.isEmpty
                                        ? 'V'
                                        : _userName[0].toUpperCase(),
                                    style: AppText.heading.copyWith(
                                      color: AppColors.rose,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Selamat datang ✦',
                                        style: AppText.caption,
                                      ),
                                      Text(
                                        _userName.isEmpty
                                            ? 'Vann Store'
                                            : _userName,
                                        style: AppText.title,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => context.go('/cart'),
                                  icon: const Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            TextField(
                              controller: _searchController,
                              onSubmitted: _searchProducts,
                              decoration: InputDecoration(
                                hintText:
                                    'Cari produk kerajinan…',
                                hintStyle: AppText.caption.copyWith(
                                  color: AppColors.muted,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppColors.muted,
                                  size: 20,
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.search),
                                  onPressed: () => _searchProducts(
                                    _searchController.text,
                                  ),
                                ),
                                filled: true,
                                fillColor: AppColors.surface,
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: AppColors.line,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Banner (Figma 05 · Beranda): 342 × 168, radius 24.
                            // Blob dari frame (-36, -44, 414, 256), teks putih,
                            // tombol pil putih, gambar berbentuk lengkung 112 × 140.
                            AspectRatio(
                              aspectRatio: 342 / 168,
                              child: BlobBackground(
                                borderRadius: BorderRadius.circular(24),
                                figmaFrame:
                                    const Rect.fromLTWH(-36, -44, 414, 256),
                                designSize: const Size(342, 168),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      20, 18, 14, 14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Dukung pengrajin lokal',
                                              style: AppText.caption.copyWith(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              'Buatan tangan,\npenuh cerita',
                                              style: AppText.title.copyWith(
                                                color: Colors.white,
                                                fontStyle: FontStyle.italic,
                                                fontWeight: FontWeight.w700,
                                                height: 1.0,
                                              ),
                                            ),
                                            const Spacer(),
                                            Material(
                                              color: Colors.white,
                                              shape: const StadiumBorder(),
                                              child: InkWell(
                                                customBorder:
                                                    const StadiumBorder(),
                                                // Tampilkan semua produk.
                                                onTap: () {
                                                  _searchController.clear();
                                                  setState(() =>
                                                      _selectedCategoryId =
                                                          null);
                                                  _loadCatalog();
                                                },
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .fromLTRB(16, 7, 10, 7),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        'Jelajahi',
                                                        style: AppText.body
                                                            .copyWith(
                                                          height: 1.2,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      const Icon(
                                                        Icons.chevron_right,
                                                        size: 18,
                                                        color: AppColors.ink,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Bentuk lengkung: atas setengah
                                      // lingkaran, bawah sudut 12.
                                      FractionallySizedBox(
                                        heightFactor: 1,
                                        child: AspectRatio(
                                          aspectRatio: 112 / 140,
                                          child: LayoutBuilder(
                                            builder: (context, c) => Container(
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF5E7E8),
                                                // Radius 999 akan diperkecil
                                                // Flutter, jadi pakai lebar/2.
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                  top: Radius.circular(
                                                      c.maxWidth / 2),
                                                  bottom:
                                                      const Radius.circular(12),
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.image_outlined,
                                                color: Color(0xFFC4B9BB),
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Kategori',
                                  style: AppText.label.copyWith(
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  'Pilihan untukmu',
                                  style: AppText.caption.copyWith(
                                    color: AppColors.muted,
                                    fontSize: AppText.sizeCaption,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _categoryChip('Semua', null),
                                  ..._categories.map(
                                    (category) => _categoryChip(
                                      category.name,
                                      category.id,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 28),
                          ]),
                        ),
                      ),

                      if (_isLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_errorMessage != null)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildError(),
                        )
                      else if (_products.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              'Produk tidak ditemukan.',
                              style: AppText.label.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                          ),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = _products[index];
                                return _productCard(product);
                              },
                              childCount: _products.length,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 18,
                              childAspectRatio: 0.67,
                            ),
                          ),
                        ),

                      const SliverToBoxAdapter(
                        child: SizedBox(height: 32),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadUserName() async {
    try {
      final user = await context.read<AuthRepository>().me();
      if (mounted) setState(() => _userName = user.name);
    } catch (_) {
      // sapaan tetap tampil tanpa nama
    }
  }

  Widget _categoryChip(String label, int? categoryId) {
    final selected = _selectedCategoryId == categoryId;

    // Chip buatan sendiri: ChoiceChip bawaan memotong label yang terpilih.
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? AppColors.rose : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? AppColors.rose : AppColors.line),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () {
            setState(() {
              _selectedCategoryId = categoryId;
            });
            _loadCatalog();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: AppText.caption.copyWith(
                fontSize: AppText.sizeBody,
                color: selected ? AppColors.onRose : AppColors.ink2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _productCard(Product product) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        context.push('/products/${product.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.goldSoft,
                child: product.photoUrl != null &&
                        product.photoUrl!.isNotEmpty
                    ? Image.network(
                        product.photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _buildProductPlaceholder(product),
                      )
                    : _buildProductPlaceholder(product),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label.copyWith(
                      color: AppColors.ink,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    _formatPrice(product.price),
                    style: AppText.label.copyWith(
                      color: AppColors.roseDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Stok: ${product.stock}',
                    style: AppText.caption.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductPlaceholder(Product product) {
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
          Positioned(
            top: 18,
            right: 18,
            child: Icon(
              Icons.favorite,
              size: 20,
              color: AppColors.rose.withValues(alpha: 0.25),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.65),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _categoryIcon(product.category?.name),
                  size: 38,
                  color: AppColors.roseDeep,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'HANDMADE',
                style: AppText.caption.copyWith(
                  color: AppColors.roseDeep,
                  fontSize: AppText.sizeCaption,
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

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_outlined,
              size: 42,
              color: AppColors.muted,
            ),

            const SizedBox(height: 12),

            Text(
              'Gagal memuat produk.',
              style: AppText.label,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            Text(
              _errorMessage ?? '',
              style: AppText.caption.copyWith(
                color: AppColors.muted,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _loadCatalog,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}