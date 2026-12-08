import 'seller.dart';

enum OrderStatus {
  menungguKonfirmasi('menunggu_konfirmasi', 'Menunggu Konfirmasi', 0),
  diproses('diproses', 'Diproses', 1),
  dikirim('dikirim', 'Dikirim', 2),
  selesai('selesai', 'Selesai', 3),
  dibatalkan('dibatalkan', 'Dibatalkan', -1);

  const OrderStatus(this.value, this.label, this.step);

  final String value;
  final String label;

  /// Posisi di tracker 4 tahap; -1 = tidak pakai tracker.
  final int step;

  static OrderStatus parse(String v) =>
      values.firstWhere((s) => s.value == v, orElse: () => menungguKonfirmasi);
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.qty,
    required this.subtotal,
  });

  final int productId;
  final String productName;
  final int price;
  final int qty;
  final int subtotal;

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: j['product_id'] as int,
        productName: j['product_name'] as String,
        price: (j['price'] as num).toInt(),
        qty: (j['qty'] as num).toInt(),
        subtotal: (j['subtotal'] as num).toInt(),
      );
}

class OrderBuyer {
  const OrderBuyer({required this.id, required this.name, this.phone});
  final int id;
  final String name;
  final String? phone;
}

class Order {
  const Order({
    required this.id,
    required this.code,
    required this.status,
    required this.statusLabel,
    required this.allowedNextStatus,
    required this.total,
    required this.shippingAddress,
    this.notes,
    this.seller,
    this.buyer,
    this.items = const [],
    this.createdAt,
  });

  final int id;
  final String code;
  final OrderStatus status;
  final String statusLabel;
  final List<OrderStatus> allowedNextStatus;
  final int total;
  final String shippingAddress;
  final String? notes;
  final Seller? seller;
  final OrderBuyer? buyer;
  final List<OrderItem> items;
  final DateTime? createdAt;

  int get totalQty => items.fold(0, (sum, i) => sum + i.qty);

  factory Order.fromJson(Map<String, dynamic> j) {
    final status = OrderStatus.parse(j['status'] as String);
    final buyer = j['buyer'];
    return Order(
      id: j['id'] as int,
      code: (j['code'] ?? '#${j['id']}') as String,
      status: status,
      statusLabel: (j['status_label'] ?? status.label) as String,
      allowedNextStatus: ((j['allowed_next_status'] ?? const []) as List)
          .map((s) => OrderStatus.parse(s as String))
          .toList(),
      total: (j['total'] as num).toInt(),
      shippingAddress: (j['shipping_address'] ?? '') as String,
      notes: j['notes'] as String?,
      seller: j['seller'] is Map
          ? Seller.fromJson(Map<String, dynamic>.from(j['seller'] as Map))
          : null,
      buyer: buyer is Map
          ? OrderBuyer(
              id: buyer['id'] as int,
              name: buyer['name'] as String,
              phone: buyer['phone'] as String?,
            )
          : null,
      items: ((j['items'] ?? const []) as List)
          .map((i) => OrderItem.fromJson(Map<String, dynamic>.from(i as Map)))
          .toList(),
      createdAt: DateTime.tryParse((j['created_at'] ?? '') as String),
    );
  }
}
