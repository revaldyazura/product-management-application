import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/widgets/admin/upload_image_section.dart';
import 'package:product_management_application/widgets/form/input_field.dart';

class ProductFormController {
  final ValueNotifier<bool> canSubmit = ValueNotifier(false);
  final ValueNotifier<bool> isSubmitting = ValueNotifier(false);
  VoidCallback? submit;

  void dispose() {
    canSubmit.dispose();
    isSubmitting.dispose();
  }
}

class AddProductForm extends StatefulWidget {
  final ProductFormController? controller;
  final Map<String, dynamic>? initialProduct;

  const AddProductForm({super.key, this.controller, this.initialProduct});

  @override
  State<AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends State<AddProductForm> {
  late final ProductFormController _controller;
  bool _ownsController = false;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _lowStockController = TextEditingController();

  File? _selectedImage;
  String? _initialNetworkImageUrl;
  final ValueNotifier<bool> _isActiveNotifier = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = ProductFormController();
      _ownsController = true;
    } else {
      _controller = widget.controller!;
    }

    _controller.submit = _onSubmit;

    // Prefill values when editing an existing product
    if (widget.initialProduct != null) {
      final p = widget.initialProduct!;
      _nameController.text = (p['name'] ?? '').toString();
      _categoryController.text = (p['category'] ?? '').toString();
      _descriptionController.text = (p['description'] ?? '').toString();
      _priceController.text = (p['unit_price'] ?? '').toString();
      _stockController.text = (p['stock'] ?? '').toString();
      _lowStockController.text = (p['low_stock'] ?? '').toString();
      final status = (p['status'] ?? 'active').toString();
      _isActiveNotifier.value = status == 'active';
      _initialNetworkImageUrl = _normalizeImageUrl((p['image_url'] ?? p['image'] ?? '').toString());
      // Validate form after prefilling so submit button state updates
      WidgetsBinding.instance.addPostFrameCallback((_) => _validateForm());
    }

    _nameController.addListener(_validateForm);
    _categoryController.addListener(_validateForm);
    _priceController.addListener(_validateForm);
    _stockController.addListener(_validateForm);
    _lowStockController.addListener(_validateForm);
  }

  // Ensure the network image URL is absolute. The API often returns a path like "/uploads/..".
  // We align with ProductCard which prefixes with http://10.0.2.2:8000 for preview.
  String? _normalizeImageUrl(String? raw) {
    if (raw == null) return null;
    final val = raw.trim();
    if (val.isEmpty) return null;
    if (val.startsWith('http://') || val.startsWith('https://')) return val;
    // Default base (same as used in ProductCard preview)
    const base = 'http://10.0.2.2:8000';
    if (val.startsWith('/')) return '$base$val';
    return '$base/$val';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _lowStockController.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _validateForm() {
    final nameOk = _nameController.text.trim().isNotEmpty;
    final categoryOk = _categoryController.text.trim().isNotEmpty;
    // final priceOk = _priceController.text.trim().isNotEmpty && (double.tryParse(_priceController.text.replaceAll('.', '').replaceAll(',', '.')) != null);
    final stockOk = _stockController.text.trim().isNotEmpty && (int.tryParse(_stockController.text.trim()) != null);
    final lowOk = _lowStockController.text.trim().isNotEmpty && (int.tryParse(_lowStockController.text.trim()) != null);

    _controller.canSubmit.value = (nameOk && categoryOk && stockOk && lowOk);
  }

  Future<void> _onSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Periksa kembali input form')));
      return;
    }

    _controller.isSubmitting.value = true;
    try {
      final product = <String, dynamic>{
        'name': _nameController.text.trim(),
        'category': _categoryController.text.trim(),
        'description': _descriptionController.text.trim(),
        'stock': int.parse(_stockController.text.trim()),
        'unit_price': double.tryParse(_priceController.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0.0,
        'low_stock': int.parse(_lowStockController.text.trim()),
        'image_url': '',
        'status': _isActiveNotifier.value ? 'active' : 'inactive',
      };

      // If editing an existing product, call update endpoint and upload image if changed
      if (widget.initialProduct != null) {
        final prod = widget.initialProduct!;
        final productId = (prod['product_id'] ?? prod['id'] ?? '').toString();
        try {
          final updated = await ProductController.updateProduct(productId, product);
          // If image changed, upload and merge
          if (_selectedImage != null) {
            final imageUrl = await ProductController.uploadProductImage(productId, _selectedImage!);
            if (imageUrl.isNotEmpty) {
              final merged = {
                ..._toJsonMapFromModel(updated),
                'image_url': imageUrl,
              };
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil diperbarui')));
                Navigator.of(context).pop(merged);
              }
              return;
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil diperbarui')));
            Navigator.of(context).pop(_toJsonMapFromModel(updated));
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memperbarui produk: $e')));
        } finally {
          _controller.isSubmitting.value = false;
        }
        return;
      }

      // Create flow
      final created = await ProductController.createProductWithImage(product, image: _selectedImage);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil ditambahkan')));
        Navigator.of(context).pop(created);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menambahkan produk: $e')));
    } finally {
      _controller.isSubmitting.value = false;
    }
  }

  Map<String, dynamic> _toJsonMapFromModel(dynamic model) {
    if (model is Map<String, dynamic>) return model;
    try {
      return {
        'product_id': model.id ?? '',
        'name': model.name ?? '',
        'category': model.category ?? '',
        'description': model.description ?? '',
        'stock': model.stock ?? 0,
        'unit_price': model.price ?? 0,
        'low_stock': model.lowStock ?? 0,
        'image_url': model.image ?? '',
        'status': model.status ?? 'active',
      };
    } catch (_) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tambah Produk',
            style: TextStyle(
              color: Color(0xFF050506),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Masukkan detail produk untuk menambahkannya ke inventaris.',
            style: TextStyle(
              color: Color(0xFF5D6471),
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              height: 1.43,
            ),
          ),
          const SizedBox(height: 20),

          ProductUploadImageSection(
            onImageSelected: (f) => setState(() => _selectedImage = f),
            networkImageUrl: _initialNetworkImageUrl,
          ),

          const SizedBox(height: 16),

          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InputField(
                  label: 'Nama Produk*',
                  hint: 'Masukan nama produk',
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Nama produk harus diisi';
                    return null;
                  },
                ),

                const SizedBox(height: 12),
                InputField(
                  label: 'Kategori Produk*',
                  hint: 'Masukan kategori produk',
                  controller: _categoryController,
                  keyboardType: TextInputType.text,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Kategori produk harus diisi';
                    return null;
                  },
                ),

                const SizedBox(height: 12),
                InputField(
                  label: 'Deskripsi Produk',
                  hint: 'Masukan deskripsi produk',
                  controller: _descriptionController,
                  keyboardType: TextInputType.multiline,
                  maxLines: 3,
                ),

                const SizedBox(height: 12),
                InputField(
                  label: 'Harga Satuan*',
                  hint: 'Masukan harga produk',
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  prefix: Padding(
                    padding: const EdgeInsets.only(left: 8, right: 4),
                    child: Text(
                      'Rp',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                InputField(
                  label: 'Stok Awal*',
                  hint: 'Masukan jumlah stok',
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                  suffix: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Text(
                      'Unit',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                _StatusSwitch(notifier: _isActiveNotifier),
                const SizedBox(height: 12),

                InputField(
                  label: 'Produk Menipis*',
                  hint: 'Masukkan jumlah stok rendah',
                  controller: _lowStockController,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Produk menipis harus diisi';
                    return null;
                  },
                  suffix: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Text('Unit', style: TextStyle(fontWeight: FontWeight.w500)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class ProductUploadImageSection extends StatefulWidget {
  final Function(File?)? onImageSelected;
  final String? networkImageUrl;

  const ProductUploadImageSection({super.key, this.onImageSelected, this.networkImageUrl});

  @override
  State<ProductUploadImageSection> createState() => _ProductUploadImageSectionState();
}

class _ProductUploadImageSectionState extends State<ProductUploadImageSection> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedImage = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
      widget.onImageSelected?.call(_selectedImage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UploadImageSection(
      file: _selectedImage,
      networkImageUrl: widget.networkImageUrl,
      onPickImage: _pickImage,
    );
  }
}


class _StatusSwitch extends StatefulWidget {
  final ValueNotifier<bool>? notifier;

  const _StatusSwitch({this.notifier});

  @override
  State<_StatusSwitch> createState() => _StatusSwitchState();
}

class _StatusSwitchState extends State<_StatusSwitch> {
  late final ValueNotifier<bool> _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = widget.notifier ?? ValueNotifier<bool>(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE7EAEF)),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status Produk',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sistem akan menandai produk sebagai “Menipis” secara otomatis jika stoknya mendekati habis.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF5D6471),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Aktif',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: _notifier,
                  builder: (context, value, _) {
                    return Switch(
                      value: value,
                      activeThumbColor: Colors.white,
                      activeTrackColor: const Color(0xFFFF7900),
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: const Color(0xFFE6E9EF),
                      onChanged: (val) => _notifier.value = val,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddProductFooter extends StatefulWidget {
  final ProductFormController? controller;
  final bool isEdit;

  const AddProductFooter({super.key, this.controller, this.isEdit = false});

  @override
  State<AddProductFooter> createState() => _AddProductFooterState();
}

class _AddProductFooterState extends State<AddProductFooter> {
  ProductFormController get _controller => widget.controller ?? ProductFormController();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12, left: 16, right: 16, bottom: 16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: ShapeDecoration(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(width: 1, color: Color(0xFFE7EAEF)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    color: Color(0xFF020C1F),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.43,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _controller.canSubmit,
              builder: (context, canSubmit, _) {
                return ValueListenableBuilder<bool>(
                  valueListenable: _controller.isSubmitting,
                  builder: (context, isSubmitting, __) {
                    return GestureDetector(
                      onTap: canSubmit && !isSubmitting ? _controller.submit : null,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: ShapeDecoration(
                          color: canSubmit ? const Color(0xFFFF7900) : const Color(0xFFC0C4CC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSubmitting) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                            if (isSubmitting) const SizedBox(width: 8),
                            Text(
                              widget.isEdit ? 'Simpan' : 'Tambah',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                                height: 1.43,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(widget.isEdit ? Icons.check : Icons.add, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
