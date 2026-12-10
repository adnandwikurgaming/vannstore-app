import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Background "blob" dari Figma (frame "Frame 1", 414 × 256): tiga kelompok
/// lingkaran yang di-blur (ungu kanan, pink kiri atas, peach kiri bawah)
/// ditambah butiran noise halus.
///
/// Dipakai di hero Welcome, hero Masuk, dan banner Beranda.
/// [quarterTurns] memutar komposisi, misalnya 1 untuk hero Welcome yang
/// di Figma diputar 90°.
class BlobBackground extends StatelessWidget {
  const BlobBackground({
    super.key,
    this.child,
    this.quarterTurns = 0,
    this.borderRadius = BorderRadius.zero,
  });

  final Widget? child;
  final int quarterTurns;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _BlobPainter(quarterTurns: quarterTurns),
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
  _BlobPainter({required this.quarterTurns});

  final int quarterTurns;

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
    final rotated = quarterTurns.isOdd;
    final w = rotated ? size.height : size.width;
    final h = rotated ? size.width : size.height;

    canvas.save();
    // Putar di tengah area, lalu skala "cover" seperti gambar.
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(quarterTurns * math.pi / 2);
    final scale = math.max(w / _designW, h / _designH);
    canvas.scale(scale);
    canvas.translate(-_designW / 2, -_designH / 2);

    // Dasar terang supaya sudut yang tidak tertutup blob tidak transparan.
    canvas.drawRect(
      const Rect.fromLTWH(-_designW, -_designH, _designW * 3, _designH * 3),
      Paint()..color = const Color(0xFFFBEFF0),
    );

    for (final b in _blobs) {
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(0, 0, 0, b.opacity),
      );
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

  /// Butiran halus seperti efek noise Figma. Seed tetap supaya polanya
  /// tidak berubah tiap kali digambar ulang.
  void _paintNoise(Canvas canvas, Size size) {
    final rnd = math.Random(5157);
    final count = (size.width * size.height * 0.35).round();
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[i * 2] = rnd.nextDouble() * size.width;
      points[i * 2 + 1] = rnd.nextDouble() * size.height;
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = const Color(0x1F000000)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BlobPainter old) => old.quarterTurns != quarterTurns;
}
