import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/order.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/vs_button.dart';
import '../data/seller_repository.dart';
import '../../../core/theme/app_text.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  List<Map<String, dynamic>> _orders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await context.read<SellerRepository>().getOrders();

      if (!mounted) return;

      final data = result['data'] as List? ?? [];

      setState(() {
        _orders = data
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memuat pesanan: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _updateStatus(int orderId, String status) async {
    try {
      await context.read<SellerRepository>().updateOrderStatus(
        orderId: orderId,
        status: status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status pesanan berhasil diperbarui.')),
      );

      await _loadOrders();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
    }
  }

  String _statusLabel(String status) {
    const labels = {
      'menunggu_konfirmasi': 'Menunggu Konfirmasi',
      'diproses': 'Diproses',
      'dikirim': 'Dikirim',
      'selesai': 'Selesai',
      'dibatalkan': 'Dibatalkan',
    };

    return labels[status] ?? status;
  }

  void _showDetail(Map<String, dynamic> order) {
    final buyer = order['buyer'] is Map
        ? Map<String, dynamic>.from(order['buyer'] as Map)
        : <String, dynamic>{};

    final items = order['items'] as List? ?? [];
    final allowed = order['allowed_next_status'] as List? ?? [];

    final orderId = (order['id'] as num).toInt();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Pesanan',
                    style: TextStyle(fontSize: AppText.sizeTitle, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  Text('Kode: ${order['code'] ?? '-'}'),
                  Text('Pembeli: ${buyer['name'] ?? '-'}'),
                  Text('Telepon: ${buyer['phone'] ?? '-'}'),
                  Text('Alamat: ${order['shipping_address'] ?? '-'}'),

                  if ((order['notes'] ?? '').toString().isNotEmpty)
                    Text('Catatan: ${order['notes']}'),

                  const Divider(height: 28),

                  const Text(
                    'Produk Dipesan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  Expanded(
                    child: ListView(
                      children: items.map<Widget>((item) {
                        final product = Map<String, dynamic>.from(item as Map);

                        final price = (product['price'] as num?)?.toInt() ?? 0;
                        final subtotal =
                            (product['subtotal'] as num?)?.toInt() ?? 0;

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            product['product_name']?.toString() ?? '-',
                          ),
                          subtitle: Text(
                            '${product['qty'] ?? 0} x ${rupiah(price)}',
                          ),
                          trailing: Text(rupiah(subtotal)),
                        );
                      }).toList(),
                    ),
                  ),

                  const Divider(),

                  Text(
                    'Total: ${rupiah((order['total'] as num?)?.toInt() ?? 0)}',
                    style: const TextStyle(
                      fontSize: AppText.sizeHeading,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (allowed.isNotEmpty) ...[
                    const Text(
                      'Ubah Status Pesanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: allowed.map<Widget>((value) {
                        final status = value.toString();

                        return VsButton(
                          label: _statusLabel(status),
                          variant: VsButtonVariant.secondary,
                          expand: false,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _updateStatus(orderId, status);
                          },
                        );
                      }).toList(),
                    ),
                  ] else
                    const Text('Pesanan sudah mencapai status akhir.'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final buyer = order['buyer'] is Map
        ? Map<String, dynamic>.from(order['buyer'] as Map)
        : <String, dynamic>{};

    final status = order['status']?.toString() ?? '';
    final total = (order['total'] as num?)?.toInt() ?? 0;

    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          order['code']?.toString() ?? '-',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pembeli: ${buyer['name'] ?? '-'}'),
              const SizedBox(height: 6),
              Text(
                rupiah(total),
                style: const TextStyle(
                  color: AppColors.rose,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              StatusPill(status: OrderStatus.parse(status)),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showDetail(order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Kelola Pesanan'))
          : null,
      body: _loading
          ? const LoadingView()
          : _error != null
          ? ErrorView(message: _error!, onRetry: _loadOrders)
          : _orders.isEmpty
          ? RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 32),
                  SizedBox(
                    height: 240,
                    child: EmptyView(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum ada pesanan masuk',
                      message: 'Pesanan baru akan muncul di sini.',
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadOrders,
              color: AppColors.rose,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _orders.length,
                itemBuilder: (context, index) =>
                    _buildOrderCard(_orders[index]),
              ),
            ),
    );
  }
}
