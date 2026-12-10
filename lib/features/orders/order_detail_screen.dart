import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/order.dart';
import '../../shared/widgets/order_tracker.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/status_pill.dart';
import 'orders_repository.dart';

/// 11 · Detail Pesanan.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<Order> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Order> _load() => context.read<OrdersRepository>().detail(widget.orderId);

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: FutureBuilder<Order>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) {
            final e = snap.error;
            final message = e is ApiException
                ? (e.statusCode == 403 || e.statusCode == 404 ? 'Pesanan tidak ditemukan.' : e.message)
                : 'Terjadi kesalahan.';
            return ErrorView(message: message, onRetry: _retry);
          }
          final order = snap.data!;
          return RefreshIndicator(
            color: AppColors.rose,
            onRefresh: () async {
              _retry();
              await _future;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _Card(children: [
                  Row(children: [
                    Expanded(child: Text(order.code, style: AppText.title.copyWith(fontSize: AppText.sizeHeading))),
                    StatusPill(status: order.status, label: order.statusLabel),
                  ]),
                  const SizedBox(height: 4),
                  Text(tanggal(order.createdAt), style: AppText.caption),
                  if (order.status != OrderStatus.dibatalkan) ...[
                    const SizedBox(height: 20),
                    OrderTracker(status: order.status),
                  ] else ...[
                    const SizedBox(height: 12),
                    Text('Pesanan ini dibatalkan oleh penjual.', style: AppText.bodyMuted),
                  ],
                ]),
                _Card(children: [
                  Row(children: [
                    const Icon(Icons.storefront_outlined, size: 18, color: AppColors.rose),
                    const SizedBox(width: 8),
                    Text(order.seller?.displayName ?? 'Toko', style: AppText.heading.copyWith(fontSize: AppText.sizeBody)),
                  ]),
                  const SizedBox(height: 12),
                  for (final item in order.items) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.productName, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                              Text('${item.qty} × ${rupiah(item.price)}', style: AppText.caption),
                            ],
                          ),
                        ),
                        Text(rupiah(item.subtotal), style: AppText.body),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(children: [
                    Text('Total', style: AppText.heading),
                    const Spacer(),
                    Text(rupiah(order.total), style: AppText.price.copyWith(fontSize: AppText.sizeHeading)),
                  ]),
                ]),
                _Card(children: [
                  _InfoRow(icon: Icons.location_on_outlined, title: 'Alamat pengiriman', value: order.shippingAddress),
                  if (order.notes != null && order.notes!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _InfoRow(icon: Icons.sticky_note_2_outlined, title: 'Catatan', value: order.notes!),
                  ],
                ]),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.value});

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.ink2),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.caption),
                const SizedBox(height: 2),
                Text(value, style: AppText.body),
              ],
            ),
          ),
        ],
      );
}
