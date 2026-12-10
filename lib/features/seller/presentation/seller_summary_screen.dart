import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/order.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/seller_repository.dart';

/// S1 Ringkasan Toko.
///
/// Sudah jalan: ambil data lewat `SellerRepository.getSummary()`, loading,
/// error + coba lagi, tarik untuk refresh, dan tampilan angka dasar.
/// TODO(Meily):
/// - ganti `_StatTile` jadi kartu sesuai Figma (ikon, warna AppColors)
/// - tap "Stok menipis" -> buka layar Kelola Produk
/// - tap pesanan terbaru -> buka layar Kelola Pesanan
/// - jadikan layar ini tab pertama di SellerShell
class SellerSummaryScreen extends StatefulWidget {
  const SellerSummaryScreen({super.key});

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

  Future<SellerSummary> _load() => context.read<SellerRepository>().getSummary();

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Ringkasan Toko')),
      body: FutureBuilder<SellerSummary>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(message: snap.error.toString(), onRetry: _refresh);
          }
          final s = snap.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(children: [
                  _StatTile(label: 'Produk aktif', value: '${s.activeProducts}'),
                  const SizedBox(width: 12),
                  _StatTile(label: 'Pesanan baru', value: '${s.newOrders}'),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _StatTile(label: 'Stok menipis', value: '${s.lowStock.length}'),
                  const SizedBox(width: 12),
                  _StatTile(label: 'Pendapatan', value: rupiah(s.revenue)),
                ]),
                const SizedBox(height: 24),
                const Text('Pesanan per status',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final status in OrderStatus.values)
                  ListTile(
                    dense: true,
                    title: Text(status.label),
                    trailing: Text('${s.ordersByStatus[status]}'),
                  ),
                const SizedBox(height: 16),
                const Text('Pesanan terbaru',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                if (s.recentOrders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Belum ada pesanan.'),
                  ),
                for (final o in s.recentOrders)
                  ListTile(
                    title: Text(o.code),
                    subtitle: Text(rupiah(o.total)),
                    trailing: StatusPill(status: o.status),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// TODO(Meily): desain ulang sesuai Figma.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.ink2)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
