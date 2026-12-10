import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Background "blob" dari Figma (frame "Frame 1", 414 × 256): tiga kelompok
/// lingkaran yang di-blur (ungu kanan, pink kiri atas, peach kiri bawah)
/// ditambah noise.
///
/// Penempatan:
/// - [figmaFrame] + [designSize]: posisi frame blob relatif terhadap kartu
///   persis seperti di Figma. Contoh banner Beranda: kartu 342 × 168,
///   frame di (-36, -44, 414, 256). Ikut melar kalau kartunya lebih lebar
///   atau lebih sempit dari desain.
/// - tanpa [figmaFrame]: blob di-skala menutupi kartu ("cover"),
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

  final Widget? child;
  final int quarterTurns;
  final BorderRadius borderRadius;
  final Rect? figmaFrame;
  final Size? designSize;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _BlobPainter(
                  quarterTurns: quarterTurns,
                  figmaFrame: figmaFrame,
                  designSize: designSize,
                  devicePixelRatio: dpr,
                ),
              ),
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

class _Blob {
  const _Blob(this.cx, this.cy, this.opacity, this.sigma, this.rings);
  final double cx, cy, opacity, sigma;

  /// (radius, warna) dari luar ke dalam.
  final List<(double, Color)> rings;
}

class _BlobPainter extends CustomPainter {
  _BlobPainter({
    required this.quarterTurns,
    required this.figmaFrame,
    required this.designSize,
    required this.devicePixelRatio,
  });

  final int quarterTurns;
  final Rect? figmaFrame;
  final Size? designSize;
  final double devicePixelRatio;

  static const _designW = 414.0;
  static const _designH = 256.0;

  // Nilai persis dari SVG Figma.
  static const _blobs = [
    _Blob(326, 132, 0.74, 47.9, [
      (133, Color(0xFFFFE5FC)),
      (119, Color(0xFFC775BC)),
      (102, Color(0xFFE087D4)),
    ]),
    _Blob(144, 73, 0.76, 47.9, [
      (133, Color(0xFFFFD8DB)),
      (119, Color(0xFFFFBEC3)),
      (102, Color(0xFFE08996)),
    ]),
    _Blob(56, 261, 0.73, 80.45, [
      (133, Color(0xFFFFEAD9)),
      (119, Color(0xFFEEC8A9)),
      (102, Color(0xFFE2B590)),
    ]),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Di Figma blob tidak punya warna dasar; di bawahnya warna halaman.
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.bg);

    canvas.save();
    final frame = figmaFrame;
    if (frame != null) {
      final sx = size.width / designSize!.width;
      final sy = size.height / designSize!.height;
      canvas.translate(frame.left * sx, frame.top * sy);
      canvas.scale(frame.width / _designW * sx, frame.height / _designH * sy);
    } else {
      final rotated = quarterTurns.isOdd;
      final w = rotated ? size.height : size.width;
      final h = rotated ? size.width : size.height;
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(quarterTurns * math.pi / 2);
      final scale = math.max(w / _designW, h / _designH);
      canvas.scale(scale);
      canvas.translate(-_designW / 2, -_designH / 2);
    }

    for (final b in _blobs) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, b.opacity));
      for (final (r, color) in b.rings) {
        canvas.drawCircle(
          Offset(b.cx, b.cy),
          r,
          Paint()
            ..color = color
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, b.sigma),
        );
      }
      canvas.restore();
    }
    canvas.restore();

    _paintNoise(canvas, size);
  }

  /// Efek noise Figma: hitam 25% di sekitar separuh piksel, satu titik per
  /// piksel layar. Seed tetap supaya polanya tidak berubah tiap digambar.
  void _paintNoise(Canvas canvas, Size size) {
    final px = 1 / devicePixelRatio;
    final cols = (size.width * devicePixelRatio).ceil();
    final rows = (size.height * devicePixelRatio).ceil();
    final rnd = math.Random(5157);
    final buf = <double>[];
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        if (rnd.nextDouble() < 0.51) {
          buf
            ..add((x + 0.5) * px)
            ..add((y + 0.5) * px);
        }
      }
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(buf),
      Paint()
        ..color = const Color(0x40000000)
        ..strokeWidth = px,
    );
  }

  @override
  bool shouldRepaint(_BlobPainter old) =>
      old.quarterTurns != quarterTurns ||
      old.figmaFrame != figmaFrame ||
      old.devicePixelRatio != devicePixelRatio;
}
