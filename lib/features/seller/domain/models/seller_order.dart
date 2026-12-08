/// Order lifecycle statuses supported by Seller screens S1 and S4.
enum SellerOrderStatus {
  waiting,
  processing,
  shipped,
  completed,
  cancelled;

  String get pillLabel => switch (this) {
        SellerOrderStatus.waiting => 'Menunggu Konfirmasi',
        SellerOrderStatus.processing => 'Diproses',
        SellerOrderStatus.shipped => 'Dikirim',
        SellerOrderStatus.completed => 'Selesai',
        SellerOrderStatus.cancelled => 'Dibatalkan',
      };

  String get shortLabel => switch (this) {
        SellerOrderStatus.waiting => 'Menunggu',
        SellerOrderStatus.processing => 'Diproses',
        SellerOrderStatus.shipped => 'Dikirim',
        SellerOrderStatus.completed => 'Selesai',
        SellerOrderStatus.cancelled => 'Dibatalkan',
      };
}

/// Line item within an incoming Seller order.
class SellerOrderItem {
  const SellerOrderItem({
    required this.productName,
    required this.quantity,
    required this.price,
  });

  final String productName;
  final int quantity;
  final int price;
}

/// Incoming order model aligned with S1 (`Perlu dikonfirmasi`) and S4 (`Pesanan Masuk`).
class SellerOrder {
  const SellerOrder({
    required this.id,
    required this.orderCode,
    required this.buyerName,
    required this.status,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.allowedNextStatuses,
  });

  final int id;
  final String orderCode;
  final String buyerName;
  final SellerOrderStatus status;
  final List<SellerOrderItem> items;
  final int totalAmount;
  final String shippingAddress;
  final List<SellerOrderStatus> allowedNextStatuses;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  /// Compact summary shown on S1 pending cards (e.g. `Boneka Amigurumi Kucing · 1 barang`).
  String get dashboardSubtitle {
    if (items.isEmpty) return '0 barang';
    final first = items.first.productName;
    return '$first · $totalQuantity barang';
  }

  /// Line item label shown on S4 cards (e.g. `1× Boneka Amigurumi Kucing`).
  String get orderLineLabel {
    if (items.isEmpty) return '';
    final first = items.first;
    final extraCount = items.length - 1;
    if (extraCount > 0) {
      return '${first.quantity}× ${first.productName} (+$extraCount lainnya)';
    }
    return '${first.quantity}× ${first.productName}';
  }

  SellerOrder copyWith({
    SellerOrderStatus? status,
    List<SellerOrderStatus>? allowedNextStatuses,
  }) {
    return SellerOrder(
      id: id,
      orderCode: orderCode,
      buyerName: buyerName,
      status: status ?? this.status,
      items: items,
      totalAmount: totalAmount,
      shippingAddress: shippingAddress,
      allowedNextStatuses: allowedNextStatuses ?? this.allowedNextStatuses,
    );
  }
}

