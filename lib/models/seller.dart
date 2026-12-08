class Seller {
  const Seller({required this.id, required this.name, this.storeName});

  final int id;
  final String name;
  final String? storeName;

  /// Nama yang ditampilkan: nama toko, kalau kosong nama penjual.
  String get displayName => (storeName == null || storeName!.isEmpty) ? name : storeName!;

  factory Seller.fromJson(Map<String, dynamic> j) => Seller(
        id: j['id'] as int,
        name: j['name'] as String,
        storeName: j['store_name'] as String?,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'store_name': storeName};

  @override
  bool operator ==(Object other) => other is Seller && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
