import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/utils/currency_formatter.dart';
import 'package:vannstore_app/core/widgets/vann_product_thumbnail.dart';
import 'package:vannstore_app/core/widgets/vann_status_pill.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';
import 'package:vannstore_app/core/widgets/vann_toggle_switch.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_product.dart';

/// Product card item matching `S2 · Produk Saya` (`71:895`-`71:971`).
class SellerProductTile extends StatelessWidget {
  const SellerProductTile({
    super.key,
    required this.product,
    required this.onToggleActive,
    required this.onEdit,
  });

  final SellerProduct product;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.isLowStock;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: VannColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VannColors.line, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          VannProductThumbnail(
            photoUrl: product.photoUrl,
            localPhotoPath: product.localPhotoPath,
            size: 60,
            borderRadius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name,
                  style: VannTypography.bodyMediumStrong(color: VannColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      CurrencyFormatter.formatIdr(product.price),
                      style: VannTypography.labelSmall(
                        color: VannColors.roseDeep,
                      ),
                    ),
                    Text(
                      '·',
                      style: VannTypography.bodySmall(color: VannColors.muted),
                    ),
                    if (isLowStock)
                      VannStatusPill(
                        label: 'Stok ${product.stock}',
                        backgroundColor: VannColors.roseSoft,
                        foregroundColor: VannColors.roseDeep,
                        iconAsset: VannIcons.alert,
                      )
                    else
                      Text(
                        'Stok ${product.stock}',
                        style: VannTypography.bodySmall(color: VannColors.ink2),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  product.isActive
                      ? product.categoryName
                      : 'Nonaktif · tidak tampil di katalog',
                  style: VannTypography.bodySmall(
                    color: product.isActive
                        ? VannColors.muted
                        : VannColors.ink2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              VannToggleSwitch(
                value: product.isActive,
                onChanged: onToggleActive,
                semanticLabel: 'Aktifkan ${product.name}',
              ),
              const SizedBox(height: 8),
              Tooltip(
                message: 'Edit produk',
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: VannSvgIcon(
                      VannIcons.edit,
                      size: 18,
                      color: VannColors.ink2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

