import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/category.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/vs_button.dart';
import 'admin_repository.dart';

/// A1 · Kelola Kategori — daftar + tambah. Tidak ada hapus.
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  late Future<List<Category>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AdminRepository>().categories();
  }

  void _reload() => setState(() => _future = context.read<AdminRepository>().categories());

  Future<void> _openAdd() async {
    final created = await showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddCategorySheet(),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kategori "${created.name}" ditambahkan')));
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        backgroundColor: AppColors.rose,
        foregroundColor: AppColors.onRose,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori'),
      ),
      body: FutureBuilder<List<Category>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const LoadingView();
          if (snap.hasError) return ErrorView(message: snap.error.toString(), onRetry: _reload);
          final items = snap.data!;
          if (items.isEmpty) {
            return const EmptyView(icon: Icons.category_outlined, title: 'Belum ada kategori');
          }
          return RefreshIndicator(
            color: AppColors.rose,
            onRefresh: () async => _reload(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _CategoryTile(category: items[i]),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.roseSoft, borderRadius: BorderRadius.circular(12)),
            child: Icon(categoryIcon(category.slug), color: AppColors.rose, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(category.name, style: AppText.heading.copyWith(fontSize: AppText.sizeBody)),
              Text(category.slug, style: AppText.caption),
            ]),
          ),
        ]),
      );
}

/// Ikon dari slug (sama dengan aturan katalog).
IconData categoryIcon(String slug) => switch (slug) {
      'rajutan' => Icons.gesture_rounded,
      'anyaman' => Icons.shopping_basket_outlined,
      'kerajinan-kayu' => Icons.carpenter_outlined,
      'perhiasan' => Icons.diamond_outlined,
      'lukisan' => Icons.palette_outlined,
      _ => Icons.grid_view_rounded,
    };

class _AddCategorySheet extends StatefulWidget {
  const _AddCategorySheet();

  @override
  State<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<_AddCategorySheet> {
  final _name = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama kategori wajib diisi.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final created = await context.read<AdminRepository>().createCategory(name);
      if (mounted) Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.fieldError('name') ?? e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tambah kategori', style: AppText.title),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(hintText: 'Mis. Gerabah', errorText: _error),
          ),
          const SizedBox(height: 16),
          VsButton(label: 'Simpan', loading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
