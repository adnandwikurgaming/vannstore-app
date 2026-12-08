import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Rounded `60×60` product thumbnail with roseTint placeholder matching Figma `Foto (placeholder)`.
class VannProductThumbnail extends StatelessWidget {
  const VannProductThumbnail({
    super.key,
    this.photoUrl,
    this.localPhotoPath,
    this.size = 60,
    this.borderRadius = 14,
  });

  final String? photoUrl;
  final String? localPhotoPath;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget content = _placeholder();

    if (localPhotoPath != null && localPhotoPath!.isNotEmpty) {
      final file = File(localPhotoPath!);
      if (file.existsSync()) {
        content = Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(),
        );
      }
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      content = Image.network(
        photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: size,
        height: size,
        color: VannColors.roseTint,
        child: content,
      ),
    );
  }

  Widget _placeholder() {
    return const Center(
      child: VannSvgIcon(
        VannIcons.image,
        size: 18,
        color: VannColors.muted,
      ),
    );
  }
}

