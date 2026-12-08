/// Summary metrics displayed in S1 (`Ringkasan Toko`).
class SellerSummary {
  const SellerSummary({
    required this.storeName,
    required this.pendingCount,
    required this.processingCount,
    required this.activeProductsCount,
    required this.lowStockCount,
  });

  final String storeName;
  final int pendingCount;
  final int processingCount;
  final int activeProductsCount;
  final int lowStockCount;
}

