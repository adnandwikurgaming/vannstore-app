import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../models/order.dart';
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

  /// Foto produk yang dipilih penjual (sudah dikecilkan oleh image_picker).
  /// Dikirim sebagai field `photo` (multipart).
  Future<FormData> _productForm(
    Map<String, dynamic> fields,
    XFile? photo,
  ) async {
    final form = FormData.fromMap(fields);
    if (photo != null) {
      form.files.add(MapEntry(
        'photo',
        MultipartFile.fromBytes(
          await photo.readAsBytes(),
          filename: photo.name.isNotEmpty ? photo.name : 'foto.jpg',
        ),
      ));
    }
    return form;
  }

  Product _parse(dynamic res) {
    final data = (res as Map)['data'] ?? res;
    return Product.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<Product> createProduct({
    required String name,
    required String description,
    required int price,
    required int stock,
    required int categoryId,
    XFile? photo,
  }) async {
    final fields = {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category_id': categoryId,
    };
    final res = await _api.post(
      '/seller/products',
      data: photo == null ? fields : await _productForm(fields, photo),
    );
    return _parse(res);
  }

  Future<Product> updateProduct({
    required int productId,
    required String name,
    required String description,
    required int price,
    required int stock,
    required int categoryId,
    XFile? photo,
  }) async {
    final fields = {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category_id': categoryId,
    };
    if (photo == null) {
      return _parse(await _api.patch('/seller/products/$productId', data: fields));
    }
    // PHP tidak membaca file multipart pada PATCH, jadi kirim POST dengan
    // method spoofing Laravel (_method=PATCH).
    final res = await _api.post(
      '/seller/products/$productId',
      data: await _productForm({...fields, '_method': 'PATCH'}, photo),
    );
    return _parse(res);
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

  // =========================
  // RINGKASAN TOKO (S1)
  // =========================

  /// Backend belum punya endpoint ringkasan, jadi dihitung di sini dari
  /// semua halaman `/seller/products` dan `/seller/orders`.
  Future<SellerSummary> getSummary({int lowStockLimit = 5}) async {
    final products = <Product>[];
    for (var page = 1;; page++) {
      final res = await getProducts(page: page);
      products.addAll(res.items);
      if (!res.hasMore) break;
    }

    final orders = <Order>[];
    for (var page = 1;; page++) {
      final res = Paginated.fromJson(await getOrders(page: page), Order.fromJson);
      orders.addAll(res.items);
      if (!res.hasMore) break;
    }

    final active = products.where((p) => p.isActive).toList();
    final countByStatus = {for (final s in OrderStatus.values) s: 0};
    for (final o in orders) {
      countByStatus[o.status] = countByStatus[o.status]! + 1;
    }
    orders.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));

    return SellerSummary(
      activeProducts: active.length,
      lowStock: active.where((p) => p.stock <= lowStockLimit).toList()
        ..sort((a, b) => a.stock.compareTo(b.stock)),
      ordersByStatus: countByStatus,
      recentOrders: orders.take(5).toList(),
      revenue: orders
          .where((o) => o.status == OrderStatus.selesai)
          .fold(0, (sum, o) => sum + o.total),
    );
  }
}

class SellerSummary {
  const SellerSummary({
    required this.activeProducts,
    required this.lowStock,
    required this.ordersByStatus,
    required this.recentOrders,
    required this.revenue,
  });

  final int activeProducts;

  /// Produk aktif dengan stok <= batas, stok paling sedikit di depan.
  final List<Product> lowStock;
  final Map<OrderStatus, int> ordersByStatus;

  /// 5 pesanan terbaru.
  final List<Order> recentOrders;

  /// Total pesanan berstatus selesai.
  final int revenue;

  int get newOrders => ordersByStatus[OrderStatus.menungguKonfirmasi]!;
}
