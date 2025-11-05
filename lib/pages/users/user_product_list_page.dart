import 'package:flutter/material.dart';
import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/routes/app_routes.dart';
import 'package:product_management_application/widgets/filter/widget_filter_bar_v2.dart';
import 'package:product_management_application/widgets/users/all_product.dart';
import 'package:product_management_application/widgets/widget_app_bar.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<ProductModel> products = [];
  bool isLoading = true;
  String selectedOrder = 'desc';
  String selectedFilter = 'created_at';
  String searchQuery = '';
  Timer? _searchDebounce;
  int pageSize = 50; // fetch a reasonable number for users

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    searchQuery = q;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _loadProducts();
    });
  }

  void _onFilterChange(String filter) {
    setState(() {
      selectedFilter = filter == 'Nama Produk'
          ? 'name'
          : filter == 'Harga Produk'
              ? 'price'
              : filter == 'Kategori'
                  ? 'category'
                  : 'status';
    });
    _sortProducts();
  }

  void _onSortChange(String order) {
    setState(() {
      selectedOrder = order.toLowerCase();
    });
    _sortProducts();
  }

  void _sortProducts() {
    if (products.isEmpty) return;
    int modifier = selectedOrder.toLowerCase() == 'desc' ? -1 : 1;
    setState(() {
      products.sort((a, b) {
        int cmp = 0;
        switch (selectedFilter) {
          case 'name':
            cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
            break;
          case 'price':
            cmp = a.price.compareTo(b.price);
            break;
          case 'category':
            cmp = a.category.toLowerCase().compareTo(b.category.toLowerCase());
            break;
          case 'created_at':
            cmp = a.createdAt.compareTo(b.createdAt);
            break;
          default:
            cmp = a.status.toLowerCase().compareTo(b.status.toLowerCase());
            break;
        }
        return cmp * modifier;
      });
    });
  }

  Future<void> _loadProducts() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await ProductController.getProducts(page: 1, size: pageSize, name: searchQuery);
      final List<ProductModel> fetched = List<ProductModel>.from(result['data'] as List<dynamic>);
      setState(() {
        products = fetched;
      });
      _sortProducts();
    } catch (e) {
      print('Unable to load products (user list): $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              CustomSearchAppBar(
                hintText: 'Cari produk...',
                onChanged: _onSearchChanged,
                menuItems: [
                  AppBarMenuItem(
                    icon: PhosphorIconsBold.storefront,
                    text: 'Management Produk',
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.productList);
                    },
                  ),
                ],
              ),
              WidgetFilterBarV2(
                onFilterChange: _onFilterChange,
                onSortChange: _onSortChange,
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : AllProduct(products: products),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
