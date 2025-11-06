import 'package:flutter/material.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/models/product_model.dart';

/// Modal dialog to change product status.
/// Returns the updated ProductModel on success, or null on cancel/error.
class ChangeStatusModal extends StatefulWidget {
  final String productId;
  final String initialStatus;

  const ChangeStatusModal({super.key, required this.productId, required this.initialStatus});

  @override
  State<ChangeStatusModal> createState() => _ChangeStatusModalState();
}

class _ChangeStatusModalState extends State<ChangeStatusModal> {
  late bool _isActive;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isActive = widget.initialStatus == 'active';
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final newStatus = _isActive ? 'active' : 'inactive';
    try {
      final ProductModel updated = await ProductController.updateProduct(widget.productId, {'status': newStatus});
      if (mounted) Navigator.of(context).pop(updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
      }
      Navigator.of(context).pop(null);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ubah Status Produk',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pilih status baru untuk produk ini. Jika dinonaktifkan, produk tidak akan muncul di daftar aktif.',
                style: TextStyle(fontSize: 13, color: Color(0xFF5D6471)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_isActive ? 'Aktif' : 'Tidak Aktif', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  Switch(
                    value: _isActive,
                    activeColor: const Color(0xFFFF7900),
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSaving ? null : () => Navigator.of(context).pop(null),
                    child: const Text('Batal', style: TextStyle(color: Color(0xFF020C1F))),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7900),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isSaving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
