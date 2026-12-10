import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../shared/widgets/vs_button.dart';
import '../cart/cart_item.dart';
import '../cart/cart_provider.dart';
import '../orders/orders_repository.dart';

/// 09 · Checkout — POST /orders, tangani 422 dan 409.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _address = TextEditingController();
  final _notes = TextEditingController();
  bool _submitting = false;
  String? _addressError;
  String? _generalError;

  /// productId → pesan galat stok dari 409.
  Map<int, String> _stockErrors = {};

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cart = context.read<CartProvider>();
    final items = cart.items;
    final address = _address.text.trim();

    setState(() {
      _addressError = address.length < 10 ? 'Alamat minimal 10 karakter.' : null;
      _generalError = null;
      _stockErrors = {};
    });
    if (_addressError != null || items.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final orders = await context.read<OrdersRepository>().checkout(
            items: items,
            shippingAddress: address,
            notes: _notes.text,
          );
      if (!mounted) return;
      cart.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(orders.length > 1
            ? '${orders.length} pesanan berhasil dibuat'
            : 'Pesanan berhasil dibuat'),
      ));
      context.go('/orders');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _addressError = e.fieldError('shipping_address');
        _stockErrors = _mapItemErrors(e, items);
        if (_addressError == null && _stockErrors.isEmpty) _generalError = e.message;
        if (e.isConflict && _stockErrors.isNotEmpty) {
          _generalError = 'Stok beberapa barang tidak cukup. Ubah jumlahnya di keranjang.';
        }
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// `errors["items.N.qty"]` / `items.N.product_id` → productId dari urutan item yang dikirim.
  Map<int, String> _mapItemErrors(ApiException e, List<CartItem> items) {
    final result = <int, String>{};
    final pattern = RegExp(r'^items\.(\d+)\.');
    e.errors.forEach((key, messages) {
      final m = pattern.firstMatch(key);
      if (m == null || messages.isEmpty) return;
      final index = int.parse(m.group(1)!);
      if (index < items.length) result[items[index].productId] = messages.first;
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final groups = cart.groupedBySeller;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text('Alamat pengiriman', style: AppText.heading),
          const SizedBox(height: 8),
          TextField(
            controller: _address,
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'Nama jalan, nomor rumah, kecamatan, kota',
              errorText: _addressError,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          Text('Catatan (opsional)', style: AppText.heading),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            maxLength: 500,
            decoration: const InputDecoration(hintText: 'Mis. warna atau titip ke satpam', counterText: ''),
          ),
          const SizedBox(height: 24),
          Row(children: [
            Text('Ringkasan', style: AppText.heading),
            const Spacer(),
            Text('${groups.length} pesanan', style: AppText.caption),
          ]),
          const SizedBox(height: 8),
          for (final entry in groups.entries)
            _SummaryCard(
              storeName: entry.key.displayName,
              items: entry.value,
              stockErrors: _stockErrors,
            ),
          if (_generalError != null)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.roseSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_generalError!, style: AppText.body.copyWith(color: AppColors.roseDeep)),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Row(children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total bayar', style: AppText.caption),
                Text(rupiah(cart.total), style: AppText.price.copyWith(fontSize: AppText.sizeHeading)),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: VsButton(
                label: 'Buat pesanan',
                loading: _submitting,
                onPressed: cart.isEmpty ? null : _submit,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.storeName, required this.items, required this.stockErrors});

  final String storeName;
  final List<CartItem> items;
  final Map<int, String> stockErrors;

  @override
  Widget build(BuildContext context) {
    final subtotal = items.fold(0, (s, i) => s + i.subtotal);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.storefront_outlined, size: 18, color: AppColors.rose),
            const SizedBox(width: 8),
            Text(storeName, style: AppText.heading.copyWith(fontSize: AppText.sizeBody)),
          ]),
          const SizedBox(height: 12),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text('${item.qty}× ${item.name}', style: AppText.body)),
                Text(rupiah(item.subtotal), style: AppText.body),
              ],
            ),
            if (stockErrors[item.productId] != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  stockErrors[item.productId]!,
                  style: AppText.caption.copyWith(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700),
                ),
              ),
            const SizedBox(height: 8),
          ],
          const Divider(),
          const SizedBox(height: 8),
          Row(children: [
            Text('Subtotal', style: AppText.bodyMuted),
            const Spacer(),
            Text(rupiah(subtotal), style: AppText.heading.copyWith(fontSize: AppText.sizeBody)),
          ]),
        ],
      ),
    );
  }
}
