import '../../../core/api/api_client.dart';
import '../../../models/paginated.dart';
import '../../../models/product.dart';

class SellerRepository {
  SellerRepository(this._api);

  final ApiClient _api;

  // =========================
  // KELOLA PRODUK
  // =========================

  Future<Paginated<Product>> getProducts({
    String? q,
    int page = 1,
  }) async {
    final res = await _api.get(
      '/seller/products',
      query: {
        'q': q,
        'page': page,
      },
    );

    return Paginated.fromJson(
      Map<String, dynamic>.from(res as Map),
      Product.fromJson,
    );
  }

  Future<Product> createProduct({
    required String name,
    required String description,
    required int price,
    required int stock,
    required int categoryId,
  }) async {
    final res = await _api.post(
      '/seller/products',
      data: {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category_id': categoryId,
      },
    );

    final data = (res as Map)['data'] ?? res;

    return Product.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String description,
    required int price,
    required int stock,
    required int categoryId,
  }) async {
    final res = await _api.patch(
      '/seller/products/$productId',
      data: {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category_id': categoryId,
      },
    );

    final data = (res as Map)['data'] ?? res;

    return Product.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<void> updateStock({
    required int productId,
    required int stock,
  }) async {
    await _api.patch(
      '/seller/products/$productId/stock',
      data: {
        'stock': stock,
      },
    );
  }

  // =========================
  // KELOLA PESANAN
  // =========================

  Future<Map<String, dynamic>> getOrders({
    int page = 1,
  }) async {
    final res = await _api.get(
      '/seller/orders',
      query: {
        'page': page,
      },
    );

    return Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final res = await _api.patch(
      '/seller/orders/$orderId/status',
      data: {
        'status': status,
      },
    );

    return Map<String, dynamic>.from(res as Map);
  }
}