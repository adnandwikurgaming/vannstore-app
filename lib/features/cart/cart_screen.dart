import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../shared/widgets/product_thumb.dart';
import '../../shared/widgets/qty_stepper.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/vs_button.dart';
import 'cart_item.dart';
import 'cart_provider.dart';

/// 08 · Keranjang — dikelompokkan per toko.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final groups = cart.groupedBySeller;

    return Scaffold(
      appBar: AppBar(title: Text('Keranjang (${cart.totalQty})')),
      body: cart.isEmpty
          ? EmptyView(
              icon: Icons.shopping_bag_outlined,
              title: 'Keranjang masih kosong',
              message: 'Yuk cari kerajinan tangan favoritmu.',
              action: VsButton(
                label: 'Mulai belanja',
                expand: false,
                onPressed: () => context.canPop() ? context.pop() : context.go('/'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (groups.length > 1)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(children: [
                      const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Barang dari ${groups.length} toko akan dibuat pesanan terpisah.',
                          style: AppText.caption.copyWith(color: AppColors.ink),
                        ),
                      ),
                    ]),
                  ),
                for (final entry in groups.entries)
                  _SellerGroup(storeName: entry.key.displayName, items: entry.value),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : _TotalBar(
              total: cart.total,
              buttonLabel: 'Checkout',
              onPressed: () => context.push('/checkout'),
            ),
    );
  }
}

class _SellerGroup extends StatelessWidget {
  const _SellerGroup({required this.storeName, required this.items});

  final String storeName;
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    final subtotal = items.fold(0, (s, i) => s + i.subtotal);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(children: [
              const Icon(Icons.storefront_outlined, size: 18, color: AppColors.rose),
              const SizedBox(width: 8),
              Expanded(child: Text(storeName, style: AppText.heading.copyWith(fontSize: AppText.sizeBody))),
            ]),
          ),
          const Divider(),
          for (final item in items) _CartRow(item: item),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(children: [
              Text('Subtotal toko', style: AppText.bodyMuted),
              const Spacer(),
              Text(rupiah(subtotal), style: AppText.heading.copyWith(fontSize: AppText.sizeBody)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final outOfStock = item.stock <= 0;
    final lowStock = !outOfStock && item.stock <= 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductThumb(url: item.photoUrl, size: 64),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(rupiah(item.price), style: AppText.price.copyWith(fontSize: AppText.sizeBody)),
                if (outOfStock || lowStock) ...[
                  const SizedBox(height: 4),
                  Text(
                    outOfStock ? 'Stok habis, hapus dari keranjang' : 'Sisa ${item.stock}',
                    style: AppText.caption.copyWith(color: outOfStock ? Theme.of(context).colorScheme.error : AppColors.gold, fontWeight: FontWeight.w700),
                  ),
                ],
                const SizedBox(height: 10),
                Row(children: [
                  QtyStepper(
                    value: item.qty,
                    max: item.stock < 1 ? item.qty : item.stock,
                    onChanged: (v) => cart.updateQty(item.productId, v),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.ink2),
                    onPressed: () => cart.remove(item.productId),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({required this.total, required this.buttonLabel, required this.onPressed});

  final int total;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
              Text('Total', style: AppText.caption),
              Text(rupiah(total), style: AppText.price.copyWith(fontSize: AppText.sizeHeading)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(child: VsButton(label: buttonLabel, onPressed: onPressed)),
        ]),
      ),
    );
  }
}
