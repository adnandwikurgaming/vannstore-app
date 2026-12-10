import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/product_thumb.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/seller_repository.dart';
import '../../../core/theme/app_text.dart';

/// S1 Ringkasan Toko.
class SellerSummaryScreen extends StatefulWidget {
  const SellerSummaryScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<SellerSummaryScreen> createState() => _SellerSummaryScreenState();
}

class _SellerSummaryScreenState extends State<SellerSummaryScreen> {
  late Future<SellerSummary> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<SellerSummary> _load() =>
      context.read<SellerRepository>().getSummary();

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Ringkasan Toko'))
          : null,
      body: FutureBuilder<SellerSummary>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(message: snap.error.toString(), onRetry: _refresh);
          }

          final summary = snap.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    _StatTile(
                      label: 'Produk aktif',
                      value: '${summary.activeProducts}',
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppColors.rose,
                      iconBackground: AppColors.roseSoft,
                    ),
                    const SizedBox(width: 12),
                    _StatTile(
                      label: 'Pesanan baru',
                      value: '${summary.newOrders}',
                      icon: Icons.receipt_long_outlined,
                      iconColor: AppColors.gold,
                      iconBackground: AppColors.goldSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StatTile(
                      label: 'Stok menipis',
                      value: '${summary.lowStock.length}',
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.success,
                      iconBackground: AppColors.successSoft,
                      onTap: () => context.go('/seller/products'),
                    ),
                    const SizedBox(width: 12),
                    _StatTile(
                      label: 'Pendapatan',
                      value: rupiah(summary.revenue),
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppColors.rose,
                      iconBackground: AppColors.roseSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const _SectionTitle(title: 'Stok menipis'),
                const SizedBox(height: 12),
                if (summary.lowStock.isEmpty)
                  const EmptyView(
                    icon: Icons.inventory_2_outlined,
                    title: 'Stok aman',
                    message: 'Belum ada produk dengan stok menipis.',
                  )
                else
                  ...summary.lowStock.map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.line),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            ProductThumb(url: product.photoUrl, size: 56),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Sisa ${product.stock}',
                              style: const TextStyle(
                                color: AppColors.rose,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                const _SectionTitle(title: 'Pesanan terbaru'),
                const SizedBox(height: 12),
                if (summary.recentOrders.isEmpty)
                  const EmptyView(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada pesanan',
                    message: 'Pesanan terbaru akan muncul di sini.',
                  )
                else
                  ...summary.recentOrders.map(
                    (order) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => context.go('/seller?tab=orders'),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.line),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.code,
                                        style: const TextStyle(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        order.buyer?.name ?? 'Pembeli',
                                        style: const TextStyle(
                                          color: AppColors.ink2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        rupiah(order.total),
                                        style: const TextStyle(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusPill(status: order.status),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: AppColors.ink,
      fontSize: AppText.sizeHeading,
      fontWeight: FontWeight.bold,
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: const BoxConstraints(minHeight: 142),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: AppText.sizeTitle,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.ink2, fontSize: AppText.sizeCaption),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
