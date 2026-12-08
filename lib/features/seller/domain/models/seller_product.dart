/// Seller catalog product model aligned with S2 and S3 Figma screens.
class SellerProduct {
  const SellerProduct({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.price,
    required this.stock,
    required this.description,
    this.photoUrl,
    this.localPhotoPath,
    this.isActive = true,
  });

  final int id;
  final String name;
  final int categoryId;
  final String categoryName;
  final int price;
  final int stock;
  final String description;
  final String? photoUrl;
  final String? localPhotoPath;
  final bool isActive;

  /// Threshold used for the "Stok menipis" filter and warning pill (`Stok 1`).
  bool get isLowStock => stock <= 3;

  SellerProduct copyWith({
    int? id,
    String? name,
    int? categoryId,
    String? categoryName,
    int? price,
    int? stock,
    String? description,
    String? photoUrl,
    String? localPhotoPath,
    bool? isActive,
  }) {
    return SellerProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      description: description ?? this.description,
      photoUrl: photoUrl ?? this.photoUrl,
      localPhotoPath: localPhotoPath ?? this.localPhotoPath,
      isActive: isActive ?? this.isActive,
    );
  }
}

