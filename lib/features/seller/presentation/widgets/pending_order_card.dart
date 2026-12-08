import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/utils/currency_formatter.dart';
import 'package:vannstore_app/core/widgets/vann_button.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_order.dart';

/// Pending order card shown in the `Perlu dikonfirmasi` list on `S1 · Ringkasan Toko`.
class PendingOrderCard extends StatelessWidget {
  const PendingOrderCard({
    super.key,
    required this.order,
    required this.onReject,
    required this.onProcess,
  });

  final SellerOrder order;
  final VoidCallback onReject;
  final VoidCallback onProcess;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: VannColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VannColors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.buyerName,
                      style: VannTypography.bodyMediumStrong(
                        color: VannColors.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.dashboardSubtitle,
                      style: VannTypography.bodySmall(color: VannColors.ink2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                CurrencyFormatter.formatIdr(order.totalAmount),
                style: VannTypography.bodyMediumStrong(color: VannColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: VannButton(
                  label: 'Tolak',
                  variant: VannButtonVariant.secondary,
                  compact: true,
                  onPressed: onReject,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: VannButton(
                  label: 'Proses pesanan',
                  variant: VannButtonVariant.primary,
                  compact: true,
                  onPressed: onProcess,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

