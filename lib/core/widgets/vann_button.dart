import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';

enum VannButtonVariant { primary, secondary, soft }

/// VannStore button matching the Figma `Button` component (`57:140`) and compact card actions.
class VannButton extends StatelessWidget {
  const VannButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = VannButtonVariant.primary,
    this.compact = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final VannButtonVariant variant;
  final bool compact;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final double height = compact ? 38 : 54;
    final double radius = compact ? 12 : 16;

    final Color bgColor = switch (variant) {
      VannButtonVariant.primary => VannColors.rose,
      VannButtonVariant.secondary => VannColors.surface,
      VannButtonVariant.soft => VannColors.roseSoft,
    };

    final Color fgColor = switch (variant) {
      VannButtonVariant.primary => VannColors.onRose,
      VannButtonVariant.secondary => VannColors.ink,
      VannButtonVariant.soft => VannColors.roseDeep,
    };

    final Border? border = variant == VannButtonVariant.secondary
        ? Border.all(color: VannColors.line)
        : null;

    final List<BoxShadow>? shadows =
        variant == VannButtonVariant.primary && !compact
            ? const [
                BoxShadow(
                  color: VannColors.roseShadow,
                  blurRadius: 11,
                  offset: Offset(0, 10),
                ),
              ]
            : null;

    final textStyle = compact
        ? VannTypography.labelSmall(color: fgColor)
        : VannTypography.titleSmall(color: fgColor);

    final child = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: border,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );

    final decorated = shadows != null
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: shadows,
            ),
            child: child,
          )
        : child;

    return expanded ? SizedBox(width: double.infinity, child: decorated) : decorated;
  }
}

