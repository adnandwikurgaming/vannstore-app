import 'category.dart';
import 'seller.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.description,
    this.isActive = true,
    this.isAvailable = true,
    this.photoUrl,
    this.category,
    this.seller,
  });

  final int id;
  final String name;
  final String? description;
  final int price;
  final int stock;
  final bool isActive;
  final bool isAvailable;
  final String? photoUrl;
  final Category? category;
  final Seller? seller;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as int,
        name: j['name'] as String,
        description: j['description'] as String?,
        price: (j['price'] as num).toInt(),
        stock: (j['stock'] as num).toInt(),
        isActive: (j['is_active'] ?? true) as bool,
        isAvailable: (j['is_available'] ?? true) as bool,
        photoUrl: j['photo_url'] as String?,
        category: j['category'] is Map
            ? Category.fromJson(Map<String, dynamic>.from(j['category'] as Map))
            : null,
        seller: j['seller'] is Map
            ? Seller.fromJson(Map<String, dynamic>.from(j['seller'] as Map))
            : null,
      );
}
