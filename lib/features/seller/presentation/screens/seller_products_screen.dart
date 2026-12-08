import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_filter_chip_row.dart';
import 'package:vannstore_app/core/widgets/vann_icon_button.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_product.dart';
import 'package:vannstore_app/features/seller/presentation/screens/seller_product_form_screen.dart';
import 'package:vannstore_app/features/seller/presentation/widgets/seller_product_tile.dart';
import 'package:vannstore_app/features/seller/state/seller_store_controller.dart';

/// `S2 · Produk Saya` (`71:867`) — Seller product catalog with status filters and quick toggle.
class SellerProductsScreen extends StatelessWidget {
  const SellerProductsScreen({
    super.key,
    required this.controller,
  });

  final SellerStoreController controller;

  @override
  Widget build(BuildContext context) {
    final products = controller.filteredProducts;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Produk Saya',
                    style: VannTypography.displayLarge(color: VannColors.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                VannIconButton(
                  iconAsset: VannIcons.plus,
                  filled: true,
                  tooltip: 'Tambah produk',
                  onPressed: () => _openForm(context),
                ),
              ],
            ),
          ),
          VannFilterChipRow<SellerProductFilter>(
            selectedValue: controller.productFilter,
            onSelected: controller.setProductFilter,
            options: [
              VannFilterOption(
                value: SellerProductFilter.all,
                label: 'Semua (${controller.allProducts.length})',
              ),
              VannFilterOption(
                value: SellerProductFilter.active,
                label: 'Aktif (${controller.activeProductsCount})',
              ),
              VannFilterOption(
                value: SellerProductFilter.inactive,
                label: 'Nonaktif (${controller.inactiveProductsCount})',
              ),
              const VannFilterOption(
                value: SellerProductFilter.lowStock,
                label: 'Stok menipis',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Belum ada produk pada filter ini.',
                        style: VannTypography.bodyMedium(color: VannColors.ink2),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return SellerProductTile(
                        product: product,
                        onToggleActive: (_) =>
                            controller.toggleProductActive(product.id),
                        onEdit: () => _openForm(context, product: product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context, {
    SellerProduct? product,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SellerProductFormScreen(
          controller: controller,
          product: product,
        ),
      ),
    );
  }
}

