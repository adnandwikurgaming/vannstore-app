import '../../core/api/api_client.dart';
import '../../models/category.dart';
import '../../models/paginated.dart';
import '../../models/product.dart';

class AdminRepository {
  AdminRepository(this._api);

  final ApiClient _api;

  Future<List<Category>> categories() async {
    final res = await _api.get('/admin/categories');
    final list = res is Map ? res['data'] as List : res as List;
    return list.map((e) => Category.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Category> createCategory(String name) async {
    final res = await _api.post('/admin/categories', data: {'name': name});
    return Category.fromJson(Map<String, dynamic>.from((res as Map)['data'] as Map));
  }

  /// Admin belum punya endpoint daftar produk sendiri, jadi pakai katalog.
  Future<Paginated<Product>> products({String? q, int page = 1}) async {
    final res = await _api.get('/products', query: {'q': q, 'page': page});
    return Paginated.fromJson(Map<String, dynamic>.from(res as Map), Product.fromJson);
  }

  Future<void> deactivate(int productId) =>
      _api.patch('/admin/products/$productId/deactivate');
}
