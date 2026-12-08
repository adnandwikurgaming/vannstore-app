import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Dashed roseTint photo upload card matching `S3 · Tambah / Edit Produk` (`71:1045`).
class PhotoUploadBox extends StatelessWidget {
  const PhotoUploadBox({
    super.key,
    required this.onTap,
    this.localPhotoPath,
    this.photoUrl,
  });

  final VoidCallback onTap;
  final String? localPhotoPath;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final hasLocalFile = localPhotoPath != null &&
        localPhotoPath!.isNotEmpty &&
        File(localPhotoPath!).existsSync();
    final hasNetwork = photoUrl != null && photoUrl!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedRoundedBorderPainter(
          color: VannColors.rose.withValues(alpha: 0.45),
          radius: 18,
        ),
        child: Container(
          height: 139,
          width: double.infinity,
          decoration: BoxDecoration(
            color: VannColors.roseTint,
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasLocalFile
              ? _ImagePreview(
                  child: Image.file(File(localPhotoPath!), fit: BoxFit.cover),
                )
              : hasNetwork
                  ? _ImagePreview(
                      child: Image.network(photoUrl!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: VannColors.surface,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: VannSvgIcon(
                              VannIcons.upload,
                              size: 20,
                              color: VannColors.rose,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Unggah foto produk',
                          style: VannTypography.bodyMediumStrong(
                            color: VannColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'JPG/PNG, maks. 2 MB',
                          style: VannTypography.bodySmall(
                            color: VannColors.muted,
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          right: 10,
          bottom: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: VannColors.ink.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Ganti foto',
              style: VannTypography.labelExtraSmall(color: VannColors.surface),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 6.0;
    const dashGap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

