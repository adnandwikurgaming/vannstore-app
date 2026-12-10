import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/product.dart';
import '../../shared/widgets/product_thumb.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/vs_button.dart';
import 'admin_repository.dart';

/// A2 · Moderasi Produk + A3 · Konfirmasi Nonaktifkan (bottom sheet).
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<Product> _products = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await context.read<AdminRepository>().products(q: _search.text.trim());
      if (mounted) setState(() => _products = res.items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  Future<void> _confirmDeactivate(Product p) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _DeactivateSheet(product: p),
    );
    if (done == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${p.name}" dinonaktifkan')));
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moderasi Produk')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Cari produk',
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.muted),
              ),
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    if (_products.isEmpty) {
      return const EmptyView(icon: Icons.search_off_rounded, title: 'Produk tidak ditemukan');
    }
    return RefreshIndicator(
      color: AppColors.rose,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: _products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final p = _products[i];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(children: [
              ProductThumb(url: p.photoUrl, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                  Text(p.seller?.displayName ?? '-', style: AppText.caption),
                  const SizedBox(height: 2),
                  Text('${rupiah(p.price)} · stok ${p.stock}', style: AppText.caption.copyWith(color: AppColors.ink)),
                ]),
              ),
              if (p.isActive)
                TextButton(
                  onPressed: () => _confirmDeactivate(p),
                  style: TextButton.styleFrom(foregroundColor: AppColors.roseDeep),
                  child: const Text('Nonaktifkan'),
                )
              else
                Text('Nonaktif', style: AppText.label.copyWith(color: AppColors.muted)),
            ]),
          );
        },
      ),
    );
  }
}

class _DeactivateSheet extends StatefulWidget {
  const _DeactivateSheet({required this.product});

  final Product product;

  @override
  State<_DeactivateSheet> createState() => _DeactivateSheetState();
}

class _DeactivateSheetState extends State<_DeactivateSheet> {
  bool _saving = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AdminRepository>().deactivate(widget.product.id);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56, height: 56,
              decoration: const BoxDecoration(color: AppColors.roseSoft, shape: BoxShape.circle),
              child: const Icon(Icons.visibility_off_outlined, color: AppColors.roseDeep),
            ),
            const SizedBox(height: 14),
            Text('Nonaktifkan produk?', style: AppText.title),
            const SizedBox(height: 6),
            Text(
              '"${widget.product.name}" tidak akan tampil lagi di katalog pembeli.',
              textAlign: TextAlign.center,
              style: AppText.bodyMuted,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: AppText.caption.copyWith(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 20),
            VsButton(label: 'Ya, nonaktifkan', loading: _saving, onPressed: _submit),
            const SizedBox(height: 8),
            VsButton(
              label: 'Batal',
              variant: VsButtonVariant.ghost,
              onPressed: _saving ? null : () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
