import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/product.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/vs_button.dart';
import '../../catalog/catalog_repository.dart';
import '../data/seller_repository.dart';
import '../../../core/theme/app_text.dart';

class SellerProductFormScreen extends StatefulWidget {
  const SellerProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<SellerProductFormScreen> createState() =>
      _SellerProductFormScreenState();
}

class _SellerProductFormScreenState extends State<SellerProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;

  List<dynamic> _categories = [];
  int? _selectedCategoryId;

  XFile? _photo;
  Uint8List? _photoBytes;

  bool _loadingCategories = true;
  bool _saving = false;
  String? _categoryError;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController = TextEditingController(text: product?.name ?? '');

    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );

    _priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );

    _stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );

    _selectedCategoryId = product?.category?.id;

    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await context.read<CatalogRepository>().categories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _loadingCategories = false;

        if (_selectedCategoryId != null &&
            !_categories.any(
              (category) => category.id == _selectedCategoryId,
            )) {
          _selectedCategoryId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingCategories = false;
        _categoryError = 'Gagal memuat kategori: $e';
      });
    }
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      // Dikecilkan & dikompres di HP supaya jauh di bawah batas 2 MB backend.
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photo = file;
        _photoBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    }
  }

  Widget _photoPicker() {
    final existing = widget.product?.photoUrl;
    final Widget preview;
    if (_photoBytes != null) {
      preview = Image.memory(_photoBytes!, fit: BoxFit.cover);
    } else if (existing != null && existing.isNotEmpty) {
      preview = Image.network(
        existing,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
      );
    } else {
      preview = const _PhotoPlaceholder();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.line),
            ),
            child: InkWell(onTap: _saving ? null : _pickPhoto, child: preview),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _saving ? null : _pickPhoto,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(
            _photoBytes != null || (existing?.isNotEmpty ?? false)
                ? 'Ganti foto'
                : 'Tambah foto',
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih kategori produk.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final repository = context.read<SellerRepository>();

      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim();
      final price = int.parse(_priceController.text.trim());
      final stock = int.parse(_stockController.text.trim());

      if (_isEditing) {
        await repository.updateProduct(
          productId: widget.product!.id,
          name: name,
          description: description,
          price: price,
          stock: stock,
          categoryId: _selectedCategoryId!,
          photo: _photo,
        );
      } else {
        await repository.createProduct(
          name: name,
          description: description,
          price: price,
          stock: stock,
          categoryId: _selectedCategoryId!,
          photo: _photo,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Produk berhasil diperbarui.'
                : 'Produk berhasil ditambahkan.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi.';
    }

    return null;
  }

  String? _priceValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Harga wajib diisi.';
    }

    final number = int.tryParse(value.trim());

    if (number == null || number <= 0) {
      return 'Harga harus berupa angka lebih dari 0.';
    }

    return null;
  }

  String? _stockValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stok wajib diisi.';
    }

    final number = int.tryParse(value.trim());

    if (number == null || number < 0) {
      return 'Stok harus berupa angka minimal 0.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(_isEditing ? 'Edit Produk' : 'Tambah Produk')),
      body: _loadingCategories
          ? const LoadingView()
          : _categoryError != null
          ? ErrorView(
              message: _categoryError!,
              onRetry: () {
                setState(() {
                  _loadingCategories = true;
                  _categoryError = null;
                });
                _loadCategories();
              },
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Informasi Produk',
                    style: TextStyle(fontSize: AppText.sizeTitle, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  _photoPicker(),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Produk',
                      hintText: 'Masukkan nama produk',
                      border: OutlineInputBorder(),
                    ),
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Produk',
                      hintText: 'Masukkan deskripsi produk',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Produk',
                      hintText: 'Contoh: 50000',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: _priceValidator,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stok Produk',
                      hintText: 'Masukkan jumlah stok',
                      border: OutlineInputBorder(),
                    ),
                    validator: _stockValidator,
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<int>(
                    initialValue: _selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Produk',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories.map<DropdownMenuItem<int>>((category) {
                      return DropdownMenuItem<int>(
                        value: category.id as int,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Silakan pilih kategori.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  VsButton(
                    onPressed: _save,
                    loading: _saving,
                    label: _isEditing ? 'Simpan Perubahan' : 'Tambah Produk',
                  ),
                ],
              ),
            ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.add_photo_alternate_outlined,
            size: 40, color: AppColors.muted),
        const SizedBox(height: 8),
        Text('Ketuk untuk menambah foto produk',
            style: AppText.bodyMuted),
        Text('JPG / PNG / WEBP', style: AppText.caption),
      ],
    );
  }
}
