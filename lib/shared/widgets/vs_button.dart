import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

enum VsButtonVariant { primary, secondary, ghost }

class VsButton extends StatelessWidget {
  const VsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = VsButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final VsButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (variant) {
      VsButtonVariant.primary => (AppColors.rose, AppColors.onRose, AppColors.rose),
      VsButtonVariant.secondary => (AppColors.surface, AppColors.ink, AppColors.line),
      VsButtonVariant.ghost => (Colors.transparent, AppColors.roseDeep, Colors.transparent),
    };
    final disabled = onPressed == null || loading;
    final child = loading
        ? SizedBox(
            width: 20, height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
              Text(label, style: AppText.label.copyWith(fontSize: AppText.sizeBody, color: fg)),
            ],
          );
    final button = Material(
      color: disabled && variant == VsButtonVariant.primary ? AppColors.muted : bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: disabled ? null : onPressed,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: child,
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
