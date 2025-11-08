import 'package:flutter/material.dart';
import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/routes/app_routes.dart';
import 'package:product_management_application/widgets/filter/widget_filter_bar_v2.dart';
import 'package:product_management_application/widgets/widget_app_bar.dart';
import 'package:product_management_application/pages/users/user_product_detail_page.dart';
import 'package:product_management_application/widgets/users/product_card.dart' as user_card;

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key, this.users = const []});
  final List<UserModel> users;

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
  // Pagination / infinite scroll state
  int currentPage = 1;
  int pageSize = 20; // use smaller pages for smoother infinite scroll
  int totalPages = 1;
  int totalItems = 0;
  bool isLoadingMore = false;
  bool hasMore = true;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _loadProducts(reset: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    searchQuery = q;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      // Reset pagination when searching
      setState(() {
        currentPage = 1;
      });
      _loadProducts(reset: true);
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

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    const threshold = 200.0; // pixels from bottom to trigger load
    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels <= threshold) {
      _loadMore();
    }
  }

  /// Load products from API. If [reset] is true, start from page 1 and clear existing items.
  Future<void> _loadProducts({bool reset = false}) async {
    if (reset) {
      setState(() {
        isLoading = true;
        currentPage = 1;
        products = [];
        hasMore = true;
      });
    } else {
      setState(() {
        isLoadingMore = true;
      });
    }

    try {
      final result = await ProductController.getProducts(
        page: currentPage,
        size: pageSize,
        name: searchQuery,
        status: 'active',
      );

      final List<ProductModel> fetched = (result['data'] as List<ProductModel>?) ?? <ProductModel>[];
      final Map<String, dynamic> pagination = (result['pagination'] as Map<String, dynamic>?) ?? {};

      setState(() {
        products.addAll(fetched);
        totalItems = pagination['totalElements'] ?? totalItems;
        totalPages = pagination['totalPages'] ?? totalPages;
        if (pagination.isNotEmpty) {
          hasMore = currentPage < (pagination['totalPages'] ?? currentPage);
        } else {
          hasMore = fetched.length >= pageSize;
        }
      });

      // Apply client-side sorting after accumulation
      _sortProducts();
    } catch (e) {
      print('Unable to load products (user list): $e');
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (isLoadingMore || !hasMore || isLoading) return;
    setState(() {
      isLoadingMore = true;
      currentPage = currentPage + 1;
    });
    try {
      await _loadProducts(reset: false);
    } finally {
      setState(() => isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = widget.users.isNotEmpty ? widget.users[0].roles : <String>[];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Column(
          children: [
            CustomSearchAppBar(
              hintText: 'Cari produk...',
              onChanged: _onSearchChanged,
              menuItems: [
                if (roles.contains('admin'))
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
            const SizedBox(height: 8),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () async => _loadProducts(reset: true),
                      child: CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.all(16),
                            sliver: SliverGrid(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final product = products[index];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ProductDetailPage(product: product),
                                        ),
                                      );
                                    },
                                    child: user_card.ProductCard(product: product),
                                  );
                                },
                                childCount: products.length,
                              ),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.65,
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Builder(
                              builder: (_) {
                                if (isLoadingMore) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }
                                if (!hasMore) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 24),
                                    child: Center(
                                      child: GestureDetector(
                                        onTap: () {
                                          _scrollController.animateTo(
                                            0,
                                            duration: const Duration(milliseconds: 400),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                        child: const Text(
                                          'Sudah sampai akhir. Ketuk untuk kembali ke atas',
                                          style: TextStyle(color: Colors.blue),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox(height: 60);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
