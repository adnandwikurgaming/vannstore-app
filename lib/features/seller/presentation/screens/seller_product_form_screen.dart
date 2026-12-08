import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_button.dart';
import 'package:vannstore_app/core/widgets/vann_icon_button.dart';
import 'package:vannstore_app/core/widgets/vann_input.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';
import 'package:vannstore_app/core/widgets/vann_toggle_switch.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_category.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_product.dart';
import 'package:vannstore_app/features/seller/presentation/widgets/photo_upload_box.dart';
import 'package:vannstore_app/features/seller/state/seller_store_controller.dart';

/// `S3 · Tambah / Edit Produk` (`71:1022`) — Create or update a Seller product.
class SellerProductFormScreen extends StatefulWidget {
  const SellerProductFormScreen({
    super.key,
    required this.controller,
    this.product,
  });

  final SellerStoreController controller;
  final SellerProduct? product;

  bool get isEditing => product != null;

  @override
  State<SellerProductFormScreen> createState() =>
      _SellerProductFormScreenState();
}

class _SellerProductFormScreenState extends State<SellerProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;

  late SellerCategory _selectedCategory;
  late bool _isActive;
  String? _localPhotoPath;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    final categories = widget.controller.categories;

    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toString() : '',
    );
    _stockController = TextEditingController(
      text: product != null ? product.stock.toString() : '',
    );
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _selectedCategory = product == null
        ? categories.first
        : categories.firstWhere(
            (c) => c.id == product.categoryId,
            orElse: () => categories.first,
          );
    _isActive = product?.isActive ?? true;
    _localPhotoPath = product?.localPhotoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VannColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(
                children: [
                  VannIconButton(
                    iconAsset: VannIcons.chevronLeft,
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  Expanded(
                    child: Text(
                      widget.isEditing ? 'Edit Produk' : 'Tambah Produk',
                      textAlign: TextAlign.center,
                      style: VannTypography.titleSmall(color: VannColors.ink),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PhotoUploadBox(
                        localPhotoPath: _localPhotoPath,
                        photoUrl: widget.product?.photoUrl,
                        onTap: _pickPhoto,
                      ),
                      const SizedBox(height: 16),
                      VannInput(
                        label: 'Nama produk',
                        controller: _nameController,
                        hintText: 'Tas Rajut Totebag',
                        leadingIconAsset: VannIcons.tag,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama produk wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _CategoryPickerField(
                        selectedCategory: _selectedCategory,
                        onTap: _openCategoryPicker,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: VannInput(
                              label: 'Harga (Rp)',
                              controller: _priceController,
                              hintText: '185000',
                              prefixText: 'Rp',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final parsed = int.tryParse(value ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Harga harus > 0.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: VannInput(
                              label: 'Stok',
                              controller: _stockController,
                              hintText: '8',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final parsed = int.tryParse(value ?? '');
                                if (parsed == null || parsed < 0) {
                                  return 'Stok tidak valid.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      VannInput(
                        label: 'Deskripsi',
                        controller: _descriptionController,
                        hintText:
                            'Tas rajut benang katun, muat laptop 14 inci.',
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Deskripsi produk wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _VisibilityToggleCard(
                        value: _isActive,
                        onChanged: (next) => setState(() => _isActive = next),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: VannColors.surface,
          border: Border(top: BorderSide(color: VannColors.line, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
            child: VannButton(
              label: widget.isEditing ? 'Simpan perubahan' : 'Simpan produk',
              onPressed: _submit,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _localPhotoPath = picked.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pemilih foto tidak tersedia di perangkat ini.'),
          ),
        );
    }
  }

  Future<void> _openCategoryPicker() async {
    final chosen = await showModalBottomSheet<SellerCategory>(
      context: context,
      backgroundColor: VannColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Kategori',
                  style: VannTypography.titleMedium(color: VannColors.ink),
                ),
                const SizedBox(height: 12),
                ...widget.controller.categories.map((category) {
                  final selected = category.id == _selectedCategory.id;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected ? VannColors.roseSoft : VannColors.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: VannSvgIcon(
                          category.iconAsset,
                          size: 20,
                          color: selected
                              ? VannColors.roseDeep
                              : VannColors.ink2,
                        ),
                      ),
                    ),
                    title: Text(
                      category.name,
                      style: VannTypography.bodyMediumStrong(
                        color: VannColors.ink,
                      ),
                    ),
                    trailing: selected
                        ? const VannSvgIcon(
                            VannIcons.check,
                            size: 18,
                            color: VannColors.roseDeep,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(category),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _selectedCategory = chosen);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    widget.controller.saveProduct(
      existingId: widget.product?.id,
      name: _nameController.text.trim(),
      category: _selectedCategory,
      price: int.parse(_priceController.text),
      stock: int.parse(_stockController.text),
      description: _descriptionController.text.trim(),
      isActive: _isActive,
      localPhotoPath: _localPhotoPath,
    );

    Navigator.of(context).pop(true);
  }
}

class _CategoryPickerField extends StatelessWidget {
  const _CategoryPickerField({
    required this.selectedCategory,
    required this.onTap,
  });

  final SellerCategory selectedCategory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kategori',
          style: VannTypography.labelSmall(color: VannColors.ink2),
        ),
        const SizedBox(height: 8),
        Material(
          color: VannColors.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: VannColors.line, width: 1),
              ),
              child: Row(
                children: [
                  VannSvgIcon(
                    selectedCategory.iconAsset,
                    size: 20,
                    color: VannColors.ink2,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      selectedCategory.name,
                      style: VannTypography.bodyLarge(color: VannColors.ink),
                    ),
                  ),
                  const VannSvgIcon(
                    VannIcons.chevronDown,
                    size: 18,
                    color: VannColors.ink2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VisibilityToggleCard extends StatelessWidget {
  const _VisibilityToggleCard({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: VannColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VannColors.line, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tampilkan di katalog',
                  style: VannTypography.bodyMediumStrong(color: VannColors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  'Matikan untuk menyembunyikan produk',
                  style: VannTypography.bodySmall(color: VannColors.ink2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          VannToggleSwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: 'Tampilkan di katalog',
          ),
        ],
      ),
    );
  }
}

