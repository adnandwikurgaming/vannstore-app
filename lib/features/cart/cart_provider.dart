import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/product.dart';
import '../../models/seller.dart';
import 'cart_item.dart';

/// Keranjang pembeli, disimpan di `shared_preferences`.
/// Kontrak ini dipakai Febriani di 07 · Detail Produk (`add`).
class CartProvider extends ChangeNotifier {
  static const _key = 'cart_v1';

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get totalQty => _items.fold(0, (sum, i) => sum + i.qty);
  int get total => _items.fold(0, (sum, i) => sum + i.subtotal);

  /// Satu toko = satu pesanan saat checkout.
  Map<Seller, List<CartItem>> get groupedBySeller {
    final map = <Seller, List<CartItem>>{};
    for (final item in _items) {
      map.putIfAbsent(item.seller, () => []).add(item);
    }
    return map;
  }

  int qtyOf(int productId) =>
      _items.where((i) => i.productId == productId).fold(0, (s, i) => s + i.qty);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      _items
        ..clear()
        ..addAll(list.map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {
      await prefs.remove(_key); // data rusak, mulai dari kosong
    }
    notifyListeners();
  }

  /// Tambah produk. Qty total tidak boleh melebihi `stock`.
  /// Mengembalikan qty yang benar-benar ditambahkan (0 kalau stok habis).
  int add(Product p, {int qty = 1}) {
    if (p.stock <= 0 || qty <= 0) return 0;
    final index = _items.indexWhere((i) => i.productId == p.id);
    if (index == -1) {
      final added = qty.clamp(1, p.stock);
      _items.add(CartItem.fromProduct(p, added));
      _changed();
      return added;
    }
    final current = _items[index];
    final next = (current.qty + qty).clamp(1, p.stock);
    _items[index] = current.copyWith(qty: next, stock: p.stock);
    _changed();
    return next - current.qty;
  }

  void updateQty(int productId, int qty) {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index == -1) return;
    if (qty <= 0) return remove(productId);
    final item = _items[index];
    _items[index] = item.copyWith(qty: qty.clamp(1, item.stock < 1 ? 1 : item.stock));
    _changed();
  }

  /// Dipakai setelah galat 409: perbarui stok yang diketahui lalu potong qty.
  void updateStock(int productId, int stock) {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index == -1) return;
    final item = _items[index];
    _items[index] = item.copyWith(stock: stock, qty: stock > 0 ? item.qty.clamp(1, stock) : item.qty);
    _changed();
  }

  void remove(int productId) {
    _items.removeWhere((i) => i.productId == productId);
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_items.map((i) => i.toJson()).toList()));
  }
}
