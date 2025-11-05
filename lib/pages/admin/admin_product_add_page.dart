import 'package:flutter/material.dart';
import 'package:product_management_application/widgets/admin/add_product_form.dart';

class ProductAddPage extends StatefulWidget {
  const ProductAddPage({super.key});

  @override
  State<ProductAddPage> createState() => _ProductAddPageState();
}

class _ProductAddPageState extends State<ProductAddPage> {
  late final ProductFormController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ProductFormController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final args = ModalRoute.of(context)!.settings.arguments;
  final Map<String, dynamic>? product = args == null
    ? null
    : (args is Map<String, dynamic> ? args : Map<String, dynamic>.from(args as Map));
  final isEdit = product != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk'),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(child: SingleChildScrollView(child: AddProductForm(controller: _controller, initialProduct: product))),
          AddProductFooter(controller: _controller, isEdit: isEdit),
        ],
      ),
    );
  }
}
