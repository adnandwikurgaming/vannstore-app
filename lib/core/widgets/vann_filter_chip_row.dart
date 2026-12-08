import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';

class VannFilterOption<T> {
  const VannFilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Horizontal scrollable pill filter bar shared by `S2 · Produk Saya` and `S4 · Pesanan Masuk`.
class VannFilterChipRow<T> extends StatelessWidget {
  const VannFilterChipRow({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<VannFilterOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = option.value == selectedValue;
          return Material(
            color: isSelected ? VannColors.ink : VannColors.surface,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => onSelected(option.value),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: isSelected
                      ? null
                      : Border.all(color: VannColors.line, width: 1),
                ),
                alignment: Alignment.center,
                child: Text(
                  option.label,
                  style: VannTypography.labelSmall(
                    color: isSelected ? VannColors.surface : VannColors.ink2,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

