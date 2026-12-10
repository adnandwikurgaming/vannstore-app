import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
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

/// 10 · Pesanan Saya — filter status di sisi aplikasi, tarik untuk refresh.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final _orders = <Order>[];
  final _scroll = ScrollController();
  OrderStatus? _filter;
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _loadMore();
    });
    _refresh();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _error = null;
      if (_orders.isEmpty) _loading = true;
    });
    try {
      final res = await context.read<OrdersRepository>().mine(page: 1);
      if (!mounted) return;
      setState(() {
        _orders
          ..clear()
          ..addAll(res.items);
        _page = 1;
        _hasMore = res.hasMore;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    try {
      final res = await context.read<OrdersRepository>().mine(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _orders.addAll(res.items);
        _page = res.currentPage;
        _hasMore = res.hasMore;
      });
    } on ApiException catch (_) {
      // biarkan; pengguna bisa tarik untuk refresh
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filter == null ? _orders : _orders.where((o) => o.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Semua', null),
                for (final s in OrderStatus.values) _chip(s.label, s),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _body(visible)),
        ],
      ),
    );
  }

  Widget _chip(String label, OrderStatus? status) {
    final selected = _filter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filter = status),
        labelStyle: AppText.label.copyWith(color: selected ? AppColors.onRose : AppColors.ink2),
        selectedColor: AppColors.rose,
        backgroundColor: AppColors.surface,
        side: BorderSide(color: selected ? AppColors.rose : AppColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      ),
    );
  }

  Widget _body(List<Order> visible) {
    if (_loading) return const LoadingView();
    if (_error != null && _orders.isEmpty) return ErrorView(message: _error!, onRetry: _refresh);

    return RefreshIndicator(
      color: AppColors.rose,
      onRefresh: _refresh,
      child: visible.isEmpty
          ? ListView(children: [
              SizedBox(
                height: 420,
                child: EmptyView(
                  icon: Icons.receipt_long_outlined,
                  title: _orders.isEmpty ? 'Belum ada pesanan' : 'Tidak ada pesanan',
                  message: _orders.isEmpty ? 'Pesanan yang kamu buat akan muncul di sini.' : 'Coba pilih status lain.',
                ),
              ),
            ])
          : ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: visible.length + (_loadingMore ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i >= visible.length) {
                  return const Padding(padding: EdgeInsets.all(16), child: LoadingView());
                }
                return _OrderCard(order: visible[i]);
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final first = order.items.isEmpty ? null : order.items.first;
    final others = order.items.length - 1;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/orders/${order.id}'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.storefront_outlined, size: 16, color: AppColors.rose),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(order.seller?.displayName ?? 'Toko',
                      style: AppText.heading.copyWith(fontSize: AppText.sizeBody), overflow: TextOverflow.ellipsis),
                ),
                StatusPill(status: order.status, label: order.statusLabel),
              ]),
              const SizedBox(height: 4),
              Text('${order.code} · ${tanggal(order.createdAt)}', style: AppText.caption),
              const SizedBox(height: 12),
              if (first != null)
                Text(
                  others > 0 ? '${first.productName} +$others barang lain' : first.productName,
                  style: AppText.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (order.status == OrderStatus.dikirim) ...[
                const SizedBox(height: 12),
                OrderTracker(status: order.status, compact: true),
              ],
              const SizedBox(height: 12),
              Row(children: [
                Text('${order.totalQty} barang', style: AppText.bodyMuted),
                const Spacer(),
                Text(rupiah(order.total), style: AppText.price),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
