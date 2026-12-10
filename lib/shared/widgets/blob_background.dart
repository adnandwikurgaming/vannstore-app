import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Background "blob" dari Figma (frame "Frame 1", 414 × 256).
///
/// Dulu digambar langsung (blur + ratusan ribu titik noise) dan bikin lag
/// di HP. Sekarang memakai gambar jadi `assets/images/blob_bg.webp`
/// (1242 × 768, 3x) yang dibuat sekali dari nilai SVG Figma yang sama.
///
/// Penempatan:
/// - [figmaFrame] + [designSize]: posisi frame blob relatif terhadap kartu
///   persis seperti di Figma. Contoh banner Beranda: kartu 342 × 168,
///   frame di (-36, -44, 414, 256).
/// - tanpa [figmaFrame]: gambar menutupi kartu ("cover"),
///   [quarterTurns] untuk memutarnya (hero Welcome diputar 90°).
class BlobBackground extends StatelessWidget {
  const BlobBackground({
    super.key,
    this.child,
    this.quarterTurns = 0,
    this.borderRadius = BorderRadius.zero,
    this.figmaFrame,
    this.designSize,
  }) : assert(figmaFrame == null || designSize != null);

  static const asset = 'assets/images/blob_bg.webp';

  final Widget? child;
  final int quarterTurns;
  final BorderRadius borderRadius;
  final Rect? figmaFrame;
  final Size? designSize;

  @override
  Widget build(BuildContext context) {
    final frame = figmaFrame;
    final Widget background = frame != null
        ? LayoutBuilder(
            builder: (context, c) {
              final sx = c.maxWidth / designSize!.width;
              final sy = c.maxHeight / designSize!.height;
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: frame.left * sx,
                    top: frame.top * sy,
                    width: frame.width * sx,
                    height: frame.height * sy,
                    child: Image.asset(asset, fit: BoxFit.fill),
                  ),
                ],
              );
            },
          )
        : RotatedBox(
            quarterTurns: quarterTurns,
            child: Image.asset(asset, fit: BoxFit.cover),
          );

    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.bg,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: background),
            ?child,
          ],
        ),
      ),
    );
  }
}
