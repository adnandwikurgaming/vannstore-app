import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/category.dart';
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
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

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

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  onPressed: () => context.go('/'),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new,
                                    size: 18,
                                  ),
                                ),
                                Text(
                                  'Vann Store',
                                  style: AppText.title.copyWith(
                                    color: AppColors.roseDeep,
                                    height: 1,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      context.push('/cart'),
                                  icon: const Icon(
                                    Icons.shopping_cart_outlined,
                                    size: 21,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            Text(
                              'A LITTLE SOMETHING LOVELY',
                              style: AppText.label.copyWith(
                                color: AppColors.rose,
                                letterSpacing: 1.5,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              'Explore Products',
                              style: AppText.display,
                            ),

                            const SizedBox(height: 20),

                            TextField(
                              controller: _searchController,
                              onSubmitted: _searchProducts,
                              decoration: InputDecoration(
                                hintText:
                                    'Search handmade products...',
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

                            const SizedBox(height: 24),

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Browse by category',
                                  style: AppText.label.copyWith(
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  'Handpicked for you',
                                  style: AppText.caption.copyWith(
                                    color: AppColors.muted,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _categoryChip('All', null),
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
                              'No products found.',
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

  Widget _categoryChip(String label, int? categoryId) {
    final selected = _selectedCategoryId == categoryId;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          setState(() {
            _selectedCategoryId = categoryId;
          });
          _loadCatalog();
        },
        selectedColor: AppColors.rose,
        backgroundColor: AppColors.surface,
        labelStyle: AppText.caption.copyWith(
          color: selected ? AppColors.onRose : AppColors.ink2,
          fontWeight:
              selected ? FontWeight.w700 : FontWeight.w500,
        ),
        side: BorderSide(
          color: selected ? AppColors.rose : AppColors.line,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        showCheckmark: false,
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
                    'Stock: ${product.stock}',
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
                  fontSize: 10,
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
              'Unable to load products.',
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
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}