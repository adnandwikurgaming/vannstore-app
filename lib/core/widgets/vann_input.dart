import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Form input matching the Figma `Input` component (`57:146`) and multiline textarea.
class VannInput extends StatelessWidget {
  const VannInput({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.leadingIconAsset,
    this.prefixText,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.validator,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? leadingIconAsset;
  final String? prefixText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: VannTypography.labelSmall(color: VannColors.ink2)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          minLines: isMultiline ? maxLines : 1,
          validator: validator,
          textInputAction: textInputAction,
          style: VannTypography.bodyLarge(color: VannColors.ink),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: VannTypography.bodyLarge(color: VannColors.muted),
            filled: true,
            fillColor: VannColors.surface,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isMultiline ? 15 : 16,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            prefixIcon: _buildPrefix(),
            border: _outline(VannColors.line),
            enabledBorder: _outline(VannColors.line),
            focusedBorder: _outline(VannColors.rose),
            errorBorder: _outline(VannColors.roseDeep),
            focusedErrorBorder: _outline(VannColors.roseDeep),
          ),
        ),
      ],
    );
  }

  Widget? _buildPrefix() {
    if (leadingIconAsset != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 16, right: 12),
        child: VannSvgIcon(
          leadingIconAsset!,
          size: 20,
          color: VannColors.muted,
        ),
      );
    }
    if (prefixText != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 16, right: 10),
        child: Text(
          prefixText!,
          style: VannTypography.bodyMediumStrong(color: VannColors.ink2),
        ),
      );
    }
    return null;
  }

  OutlineInputBorder _outline(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: 1),
      );
}

