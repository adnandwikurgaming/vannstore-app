import '../../core/api/api_client.dart';
import '../../models/category.dart';
import '../../models/paginated.dart';
import '../../models/product.dart';

class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  Future<Paginated<Product>> products({
    String? q,
    int? categoryId,
    int page = 1,
  }) async {
    final res = await _api.get(
      '/products',
      query: {
        'q': q,
        'category_id': categoryId,
        'page': page,
      },
    );

    return Paginated.fromJson(
      Map<String, dynamic>.from(res as Map),
      Product.fromJson,
    );
  }

  Future<Product> productDetail(int id) async {
    final res = await _api.get('/products/$id');
    final data = (res as Map)['data'] ?? res;

    return Product.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<List<Category>> categories() async {
    final res = await _api.get('/categories');
    final list = res is Map ? res['data'] as List : res as List;

    return list
        .map((e) => Category.fromJson(
              Map<String, dynamic>.from(e as Map),
            ))
        .toList();
  }
}