import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/utils/currency_formatter.dart';
import 'package:vannstore_app/core/widgets/vann_button.dart';
import 'package:vannstore_app/core/widgets/vann_status_pill.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_order.dart';

/// Incoming order card matching `S4 · Pesanan Masuk` (`71:1124`-`71:1191`).
class SellerOrderCard extends StatelessWidget {
  const SellerOrderCard({
    super.key,
    required this.order,
    required this.onUpdateStatus,
  });

  final SellerOrder order;
  final ValueChanged<SellerOrderStatus> onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    final pillSpec = _pillSpecFor(order.status);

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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      order.orderCode,
                      style: VannTypography.bodySmall(color: VannColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              VannStatusPill(
                label: order.status.pillLabel,
                backgroundColor: pillSpec.background,
                foregroundColor: pillSpec.foreground,
                iconAsset: pillSpec.iconAsset,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  order.orderLineLabel,
                  style: VannTypography.bodyMedium(color: VannColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                CurrencyFormatter.formatIdr(order.totalAmount),
                style: VannTypography.bodyMediumStrong(color: VannColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const VannSvgIcon(
                VannIcons.pin,
                size: 14,
                color: VannColors.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.shippingAddress,
                  style: VannTypography.bodySmall(color: VannColors.ink2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (order.allowedNextStatuses.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildActions(),
          ],
        ],
      ),
    );
  }

  Widget _buildActions() {
    final canCancel =
        order.allowedNextStatuses.contains(SellerOrderStatus.cancelled);
    final forwardStatus = order.allowedNextStatuses.firstWhere(
      (s) => s != SellerOrderStatus.cancelled,
      orElse: () => order.status,
    );
    final hasForward = forwardStatus != order.status;

    return Row(
      children: [
        if (canCancel)
          Expanded(
            child: VannButton(
              label: 'Batalkan',
              variant: VannButtonVariant.secondary,
              compact: true,
              onPressed: () => onUpdateStatus(SellerOrderStatus.cancelled),
            ),
          ),
        if (canCancel && hasForward) const SizedBox(width: 8),
        if (hasForward)
          Expanded(
            child: VannButton(
              label: _forwardActionLabel(forwardStatus),
              variant: VannButtonVariant.primary,
              compact: true,
              onPressed: () => onUpdateStatus(forwardStatus),
            ),
          ),
      ],
    );
  }

  String _forwardActionLabel(SellerOrderStatus target) => switch (target) {
        SellerOrderStatus.processing => 'Proses pesanan',
        SellerOrderStatus.shipped => 'Tandai dikirim',
        SellerOrderStatus.completed => 'Tandai selesai',
        _ => target.shortLabel,
      };

  _OrderPillSpec _pillSpecFor(SellerOrderStatus status) => switch (status) {
        SellerOrderStatus.waiting => const _OrderPillSpec(
            background: VannColors.amberTint,
            foreground: VannColors.amberInk,
            iconAsset: VannIcons.clock,
          ),
        SellerOrderStatus.processing => const _OrderPillSpec(
            background: VannColors.roseSoft,
            foreground: VannColors.roseDeep,
            iconAsset: VannIcons.package,
          ),
        SellerOrderStatus.shipped => const _OrderPillSpec(
            background: VannColors.ink,
            foreground: VannColors.surface,
            iconAsset: VannIcons.truck,
          ),
        SellerOrderStatus.completed => const _OrderPillSpec(
            background: VannColors.successTint,
            foreground: VannColors.successInk,
            iconAsset: VannIcons.check,
          ),
        SellerOrderStatus.cancelled => const _OrderPillSpec(
            background: VannColors.roseTint,
            foreground: VannColors.ink2,
            iconAsset: VannIcons.alert,
          ),
      };
}

class _OrderPillSpec {
  const _OrderPillSpec({
    required this.background,
    required this.foreground,
    required this.iconAsset,
  });

  final Color background;
  final Color foreground;
  final String iconAsset;
}

