import '../../models/product.dart';
import '../../models/seller.dart';

/// Salinan data produk saat dimasukkan ke keranjang (disimpan lokal sebagai JSON).
class CartItem {
  const CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.stock,
    required this.seller,
    required this.qty,
    this.photoUrl,
  });

  final int productId;
  final String name;
  final int price;
  final int stock;
  final String? photoUrl;
  final Seller seller;
  final int qty;

  int get subtotal => price * qty;

  factory CartItem.fromProduct(Product p, int qty) => CartItem(
        productId: p.id,
        name: p.name,
        price: p.price,
        stock: p.stock,
        photoUrl: p.photoUrl,
        seller: p.seller ?? const Seller(id: 0, name: 'Toko'),
        qty: qty,
      );

  CartItem copyWith({int? qty, int? stock}) => CartItem(
        productId: productId,
        name: name,
        price: price,
        stock: stock ?? this.stock,
        photoUrl: photoUrl,
        seller: seller,
        qty: qty ?? this.qty,
      );

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        productId: j['product_id'] as int,
        name: j['name'] as String,
        price: j['price'] as int,
        stock: j['stock'] as int,
        photoUrl: j['photo_url'] as String?,
        seller: Seller.fromJson(Map<String, dynamic>.from(j['seller'] as Map)),
        qty: j['qty'] as int,
      );

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'name': name,
        'price': price,
        'stock': stock,
        'photo_url': photoUrl,
        'seller': seller.toJson(),
        'qty': qty,
      };
}
