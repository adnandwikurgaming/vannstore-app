import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Circular `44×44` icon button matching Figma `IconButton` (`57:141`) and filled add button.
class VannIconButton extends StatelessWidget {
  const VannIconButton({
    super.key,
    required this.iconAsset,
    required this.onPressed,
    this.tooltip,
    this.filled = false,
  });

  final String iconAsset;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: filled ? VannColors.rose : VannColors.surface,
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: VannColors.line, width: 1),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: VannSvgIcon(
              iconAsset,
              size: 20,
              color: filled ? VannColors.onRose : VannColors.ink,
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

