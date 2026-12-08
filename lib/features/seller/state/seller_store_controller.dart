import 'package:flutter/foundation.dart';
import 'package:vannstore_app/features/seller/data/seller_dummy_data.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_category.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_order.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_product.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_summary.dart';

enum SellerProductFilter { all, active, inactive, lowStock }

enum SellerOrderFilter { all, waiting, processing, shipped, completed }

/// In-memory Seller module state shared across S1, S2, S3, and S4.
class SellerStoreController extends ChangeNotifier {
  SellerStoreController({
    this.storeName = SellerDummyData.storeName,
    List<SellerCategory>? categories,
    List<SellerProduct>? products,
    List<SellerOrder>? orders,
  })  : _categories = List.unmodifiable(categories ?? SellerDummyData.categories),
        _products = List<SellerProduct>.from(
          products ?? SellerDummyData.initialProducts(),
        ),
        _orders = List<SellerOrder>.from(
          orders ?? SellerDummyData.initialOrders(),
        );

  final String storeName;
  final List<SellerCategory> _categories;
  final List<SellerProduct> _products;
  final List<SellerOrder> _orders;

  int _selectedTabIndex = 0;
  SellerProductFilter _productFilter = SellerProductFilter.all;
  SellerOrderFilter _orderFilter = SellerOrderFilter.all;

  int get selectedTabIndex => _selectedTabIndex;
  SellerProductFilter get productFilter => _productFilter;
  SellerOrderFilter get orderFilter => _orderFilter;

  List<SellerCategory> get categories => _categories;
  List<SellerProduct> get allProducts => List.unmodifiable(_products);
  List<SellerOrder> get allOrders => List.unmodifiable(_orders);

  int get activeProductsCount => _products.where((p) => p.isActive).length;
  int get inactiveProductsCount => _products.where((p) => !p.isActive).length;
  int get lowStockProductsCount => _products.where((p) => p.isLowStock).length;

  int get waitingOrdersCount =>
      _orders.where((o) => o.status == SellerOrderStatus.waiting).length;
  int get processingOrdersCount =>
      _orders.where((o) => o.status == SellerOrderStatus.processing).length;

  SellerSummary get summary => SellerSummary(
        storeName: storeName,
        pendingCount: waitingOrdersCount,
        processingCount: processingOrdersCount,
        activeProductsCount: activeProductsCount,
        lowStockCount: lowStockProductsCount,
      );

  List<SellerOrder> get pendingOrders => _orders
      .where((o) => o.status == SellerOrderStatus.waiting)
      .toList(growable: false);

  List<SellerProduct> get filteredProducts => switch (_productFilter) {
        SellerProductFilter.all => List.unmodifiable(_products),
        SellerProductFilter.active =>
          _products.where((p) => p.isActive).toList(growable: false),
        SellerProductFilter.inactive =>
          _products.where((p) => !p.isActive).toList(growable: false),
        SellerProductFilter.lowStock =>
          _products.where((p) => p.isLowStock).toList(growable: false),
      };

  List<SellerOrder> get filteredOrders => switch (_orderFilter) {
        SellerOrderFilter.all => List.unmodifiable(_orders),
        SellerOrderFilter.waiting => _orders
            .where((o) => o.status == SellerOrderStatus.waiting)
            .toList(growable: false),
        SellerOrderFilter.processing => _orders
            .where((o) => o.status == SellerOrderStatus.processing)
            .toList(growable: false),
        SellerOrderFilter.shipped => _orders
            .where((o) => o.status == SellerOrderStatus.shipped)
            .toList(growable: false),
        SellerOrderFilter.completed => _orders
            .where((o) => o.status == SellerOrderStatus.completed)
            .toList(growable: false),
      };

  void selectTab(int index) {
    if (index < 0 || index > 2 || index == _selectedTabIndex) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void openOrdersWithFilter(SellerOrderFilter filter) {
    _orderFilter = filter;
    _selectedTabIndex = 2;
    notifyListeners();
  }

  void openProductsWithFilter(SellerProductFilter filter) {
    _productFilter = filter;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void setProductFilter(SellerProductFilter filter) {
    if (_productFilter == filter) return;
    _productFilter = filter;
    notifyListeners();
  }

  void setOrderFilter(SellerOrderFilter filter) {
    if (_orderFilter == filter) return;
    _orderFilter = filter;
    notifyListeners();
  }

  void toggleProductActive(int productId) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;
    final current = _products[index];
    _products[index] = current.copyWith(isActive: !current.isActive);
    notifyListeners();
  }

  void saveProduct({
    int? existingId,
    required String name,
    required SellerCategory category,
    required int price,
    required int stock,
    required String description,
    required bool isActive,
    String? localPhotoPath,
  }) {
    if (existingId != null) {
      final index = _products.indexWhere((p) => p.id == existingId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(
          name: name,
          categoryId: category.id,
          categoryName: category.name,
          price: price,
          stock: stock,
          description: description,
          isActive: isActive,
          localPhotoPath: localPhotoPath ?? _products[index].localPhotoPath,
        );
        notifyListeners();
        return;
      }
    }

    final nextId = _products.isEmpty
        ? 1
        : _products.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;
    _products.insert(
      0,
      SellerProduct(
        id: nextId,
        name: name,
        categoryId: category.id,
        categoryName: category.name,
        price: price,
        stock: stock,
        description: description,
        localPhotoPath: localPhotoPath,
        isActive: isActive,
      ),
    );
    notifyListeners();
  }

  void updateOrderStatus(int orderId, SellerOrderStatus nextStatus) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    final current = _orders[index];
    if (!current.allowedNextStatuses.contains(nextStatus)) return;

    final nextAllowed = switch (nextStatus) {
      SellerOrderStatus.processing => const [
          SellerOrderStatus.shipped,
          SellerOrderStatus.cancelled,
        ],
      SellerOrderStatus.shipped => const [SellerOrderStatus.completed],
      SellerOrderStatus.waiting => const [
          SellerOrderStatus.processing,
          SellerOrderStatus.cancelled,
        ],
      SellerOrderStatus.completed || SellerOrderStatus.cancelled =>
        const <SellerOrderStatus>[],
    };

    _orders[index] = current.copyWith(
      status: nextStatus,
      allowedNextStatuses: nextAllowed,
    );
    notifyListeners();
  }
}

