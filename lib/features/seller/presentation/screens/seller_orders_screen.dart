import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_filter_chip_row.dart';
import 'package:vannstore_app/features/seller/presentation/widgets/seller_order_card.dart';
import 'package:vannstore_app/features/seller/state/seller_store_controller.dart';

/// `S4 · Pesanan Masuk` (`71:1097`) — Incoming Seller orders with status filters and workflow actions.
class SellerOrdersScreen extends StatelessWidget {
  const SellerOrdersScreen({
    super.key,
    required this.controller,
  });

  final SellerStoreController controller;

  @override
  Widget build(BuildContext context) {
    final orders = controller.filteredOrders;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 12),
            child: Text(
              'Pesanan Masuk',
              style: VannTypography.displayLarge(color: VannColors.ink),
            ),
          ),
          VannFilterChipRow<SellerOrderFilter>(
            selectedValue: controller.orderFilter,
            onSelected: controller.setOrderFilter,
            options: [
              const VannFilterOption(
                value: SellerOrderFilter.all,
                label: 'Semua',
              ),
              VannFilterOption(
                value: SellerOrderFilter.waiting,
                label: 'Menunggu (${controller.waitingOrdersCount})',
              ),
              VannFilterOption(
                value: SellerOrderFilter.processing,
                label: 'Diproses (${controller.processingOrdersCount})',
              ),
              const VannFilterOption(
                value: SellerOrderFilter.shipped,
                label: 'Dikirim',
              ),
              const VannFilterOption(
                value: SellerOrderFilter.completed,
                label: 'Selesai',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Belum ada pesanan pada status ini.',
                        style: VannTypography.bodyMedium(color: VannColors.ink2),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return SellerOrderCard(
                        order: order,
                        onUpdateStatus: (nextStatus) {
                          controller.updateOrderStatus(order.id, nextStatus);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${order.orderCode}: status diperbarui ke ${nextStatus.pillLabel}.',
                                ),
                              ),
                            );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

