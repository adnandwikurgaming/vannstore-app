import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../models/product.dart';
import '../../catalog/catalog_repository.dart';
import '../data/seller_repository.dart';

class SellerProductFormScreen extends StatefulWidget {
  const SellerProductFormScreen({
    super.key,
    this.product,
  });

  final Product? product;

  @override
  State<SellerProductFormScreen> createState() =>
      _SellerProductFormScreenState();
}

class _SellerProductFormScreenState
    extends State<SellerProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;

  List<dynamic> _categories = [];
  int? _selectedCategoryId;

  bool _loadingCategories = true;
  bool _saving = false;
  String? _categoryError;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController = TextEditingController(
      text: product?.name ?? '',
    );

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
      final categories =
          await context.read<CatalogRepository>().categories();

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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih kategori produk.'),
        ),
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
        );
      } else {
        await repository.createProduct(
          name: name,
          description: description,
          price: price,
          stock: stock,
          categoryId: _selectedCategoryId!,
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
        ),
      );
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
      backgroundColor: const Color(0xFFFAF6F3),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Produk' : 'Tambah Produk',
        ),
      ),
      body: _loadingCategories
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _categoryError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_categoryError!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _loadingCategories = true;
                              _categoryError = null;
                            });
                            _loadCategories();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Informasi Produk',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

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
                        // `value` supaya jalan di Flutter 3.32; ganti ke `initialValue`
                        // setelah semua anggota memakai Flutter yang sama (>= 3.35).
                        // ignore: deprecated_member_use
                        value: _selectedCategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Kategori Produk',
                          border: OutlineInputBorder(),
                        ),
                        items: _categories.map<DropdownMenuItem<int>>(
                          (category) {
                            return DropdownMenuItem<int>(
                              value: category.id as int,
                              child: Text(category.name),
                            );
                          },
                        ).toList(),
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

                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF91485B),
                            foregroundColor: Colors.white,
                          ),
                          child: _saving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _isEditing
                                      ? 'Simpan Perubahan'
                                      : 'Tambah Produk',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}