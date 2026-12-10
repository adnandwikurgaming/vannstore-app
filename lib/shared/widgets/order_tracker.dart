import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/order.dart';

/// Tracker 4 tahap: menunggu → diproses → dikirim → selesai.
/// Untuk `dibatalkan` jangan tampilkan tracker, cukup [StatusPill].
class OrderTracker extends StatelessWidget {
  const OrderTracker({super.key, required this.status, this.compact = false});

  final OrderStatus status;
  final bool compact;

  static const _labels = ['Menunggu', 'Diproses', 'Dikirim', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    final current = status.step;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 4; i++) ...[
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _line(i > 0 && i <= current)),
                    _dot(done: i <= current, active: i == current),
                    Expanded(child: _line(i < 3 && i < current)),
                  ],
                ),
                if (!compact) ...[
                  const SizedBox(height: 6),
                  Text(
                    _labels[i],
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(
                      fontSize: AppText.sizeCaption,
                      color: i <= current ? AppColors.ink : AppColors.muted,
                      fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _line(bool done) => Container(height: 2, color: done ? AppColors.rose : AppColors.line);

  Widget _dot({required bool done, required bool active}) {
    final size = compact ? 10.0 : 16.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.rose : AppColors.surface,
        border: Border.all(color: done ? AppColors.rose : AppColors.line, width: 2),
        boxShadow: active && !compact
            ? [BoxShadow(color: AppColors.rose.withValues(alpha: 0.25), blurRadius: 0, spreadRadius: 4)]
            : null,
      ),
    );
  }
}
