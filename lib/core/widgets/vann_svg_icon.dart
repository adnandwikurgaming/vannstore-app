import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';

/// Renders a bundled SVG icon from [VannIcons] with optional tint and sizing.
class VannSvgIcon extends StatelessWidget {
  const VannSvgIcon(
    this.assetPath, {
    super.key,
    this.size = 24,
    this.color = VannColors.ink,
  });

  final String assetPath;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

