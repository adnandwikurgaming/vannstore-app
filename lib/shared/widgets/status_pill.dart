import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/order.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.label});

  final OrderStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      OrderStatus.menungguKonfirmasi => (AppColors.goldSoft, AppColors.gold),
      OrderStatus.diproses => (AppColors.roseSoft, AppColors.roseDeep),
      OrderStatus.dikirim => (AppColors.roseSoft, AppColors.rose),
      OrderStatus.selesai => (AppColors.successSoft, AppColors.success),
      OrderStatus.dibatalkan => (AppColors.line, AppColors.ink2),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(label ?? status.label, style: AppText.label.copyWith(color: fg, fontSize: AppText.sizeCaption)),
    );
  }
}
