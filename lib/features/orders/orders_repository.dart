import '../../core/api/api_client.dart';
import '../../models/order.dart';
import '../../models/paginated.dart';
import '../cart/cart_item.dart';

class OrdersRepository {
  OrdersRepository(this._api);

  final ApiClient _api;

  /// POST /orders → array pesanan (satu per toko). 409 kalau stok kurang.
  Future<List<Order>> checkout({
    required List<CartItem> items,
    required String shippingAddress,
    String? notes,
  }) async {
    final res = await _api.post('/orders', data: {
      'items': [
        for (final i in items) {'product_id': i.productId, 'qty': i.qty},
      ],
      'shipping_address': shippingAddress,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
    return ((res as Map)['data'] as List)
        .map((e) => Order.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Paginated<Order>> mine({int page = 1}) async {
    final res = await _api.get('/orders/me', query: {'page': page});
    return Paginated.fromJson(Map<String, dynamic>.from(res as Map), Order.fromJson);
  }

  Future<Order> detail(int id) async {
    final res = await _api.get('/orders/$id');
    return Order.fromJson(Map<String, dynamic>.from((res as Map)['data'] as Map));
  }
}
