import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Foto produk; kalau `photo_url` null tampilkan placeholder seperti di Figma.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, this.url, this.size = 64, this.radius = 12});

  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: AppColors.roseTint,
      alignment: Alignment.center,
      child: Icon(Icons.image_outlined, color: AppColors.rose.withValues(alpha: 0.5), size: size * 0.4),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? placeholder
            : Image.network(url!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
      ),
    );
  }
}
