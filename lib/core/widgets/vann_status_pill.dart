import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Compact `24px`-tall status badge pill used for order statuses and low-stock warnings.
class VannStatusPill extends StatelessWidget {
  const VannStatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.iconAsset,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconAsset != null) ...[
            VannSvgIcon(iconAsset!, size: 13, color: foregroundColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: VannTypography.labelExtraSmall(color: foregroundColor),
          ),
        ],
      ),
    );
  }
}

