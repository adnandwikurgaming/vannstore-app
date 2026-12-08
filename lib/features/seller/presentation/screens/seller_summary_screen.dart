import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_order.dart';
import 'package:vannstore_app/features/seller/presentation/widgets/pending_order_card.dart';
import 'package:vannstore_app/features/seller/presentation/widgets/seller_stat_card.dart';
import 'package:vannstore_app/features/seller/state/seller_store_controller.dart';

/// `S1 · Ringkasan Toko` (`71:763`) — Store overview metrics and pending order actions.
class SellerSummaryScreen extends StatelessWidget {
  const SellerSummaryScreen({
    super.key,
    required this.controller,
  });

  final SellerStoreController controller;

  @override
  Widget build(BuildContext context) {
    final summary = controller.summary;
    final pendingOrders = controller.pendingOrders;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        children: [
          _StoreHeader(storeName: summary.storeName),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SellerStatCard(
                  count: summary.pendingCount,
                  label: 'Perlu dikonfirmasi',
                  iconAsset: VannIcons.clock,
                  cardColor: VannColors.amberTint,
                  iconBadgeColor: VannColors.surface,
                  iconColor: VannColors.amberInk,
                  onTap: () => controller.openOrdersWithFilter(
                    SellerOrderFilter.waiting,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SellerStatCard(
                  count: summary.processingCount,
                  label: 'Sedang diproses',
                  iconAsset: VannIcons.package,
                  cardColor: VannColors.roseSoft,
                  iconBadgeColor: VannColors.surface,
                  iconColor: VannColors.roseDeep,
                  onTap: () => controller.openOrdersWithFilter(
                    SellerOrderFilter.processing,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SellerStatCard(
                  count: summary.activeProductsCount,
                  label: 'Produk aktif',
                  iconAsset: VannIcons.tag,
                  cardColor: VannColors.surface,
                  iconBadgeColor: VannColors.bg,
                  iconColor: VannColors.ink,
                  showBorder: true,
                  onTap: () => controller.openProductsWithFilter(
                    SellerProductFilter.active,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SellerStatCard(
                  count: summary.lowStockCount,
                  label: 'Stok menipis',
                  iconAsset: VannIcons.alert,
                  cardColor: VannColors.surface,
                  iconBadgeColor: VannColors.roseSoft,
                  iconColor: VannColors.roseDeep,
                  showBorder: true,
                  onTap: () => controller.openProductsWithFilter(
                    SellerProductFilter.lowStock,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Perlu dikonfirmasi',
                  style: VannTypography.titleMedium(color: VannColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => controller.openOrdersWithFilter(
                  SellerOrderFilter.waiting,
                ),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Lihat semua',
                    style: VannTypography.labelSmall(
                      color: VannColors.roseDeep,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (pendingOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: VannColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: VannColors.line),
              ),
              child: Text(
                'Semua pesanan sudah dikonfirmasi.',
                textAlign: TextAlign.center,
                style: VannTypography.bodyMedium(color: VannColors.ink2),
              ),
            )
          else
            ...pendingOrders.map(
              (order) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PendingOrderCard(
                  order: order,
                  onReject: () {
                    controller.updateOrderStatus(
                      order.id,
                      SellerOrderStatus.cancelled,
                    );
                    _showFeedback(
                      context,
                      'Pesanan ${order.orderCode} ditolak.',
                    );
                  },
                  onProcess: () {
                    controller.updateOrderStatus(
                      order.id,
                      SellerOrderStatus.processing,
                    );
                    _showFeedback(
                      context,
                      'Pesanan ${order.orderCode} mulai diproses.',
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.storeName});

  final String storeName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: VannColors.rose,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: VannSvgIcon(
              VannIcons.store,
              size: 22,
              color: VannColors.onRose,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Toko kamu',
                style: VannTypography.bodySmall(color: VannColors.muted),
              ),
              const SizedBox(height: 2),
              Text(
                storeName,
                style: VannTypography.storeTitle(color: VannColors.ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

