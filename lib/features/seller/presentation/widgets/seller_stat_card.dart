import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Metric card used in the 2×2 `Statistik` grid on `S1 · Ringkasan Toko`.
class SellerStatCard extends StatelessWidget {
  const SellerStatCard({
    super.key,
    required this.count,
    required this.label,
    required this.iconAsset,
    required this.cardColor,
    required this.iconBadgeColor,
    required this.iconColor,
    this.showBorder = false,
    this.onTap,
  });

  final int count;
  final String label;
  final String iconAsset;
  final Color cardColor;
  final Color iconBadgeColor;
  final Color iconColor;
  final bool showBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 126,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: showBorder
                ? Border.all(color: VannColors.line, width: 1)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBadgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: VannSvgIcon(iconAsset, size: 16, color: iconColor),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count.toString(),
                    style: VannTypography.statNumber(color: VannColors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: VannTypography.bodySmall(color: VannColors.ink2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

