import 'dart:async';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/routes/app_routes.dart';
import 'package:product_management_application/widgets/filter/widget_filter_bar_v2.dart';
import 'package:product_management_application/widgets/admin/product_card.dart';
import 'package:product_management_application/widgets/widget_app_bar.dart';
import 'package:product_management_application/widgets/widget_floating_button.dart';
import 'package:product_management_application/pages/admin/admin_product_add_page.dart';

class AdminProductListPage extends StatefulWidget {
  const AdminProductListPage({super.key});

  @override
  State<AdminProductListPage> createState() => _AdminProductListPageState();
}

class _AdminProductListPageState extends State<AdminProductListPage> {
  List<ProductModel> products = [];
  bool isLoading = true;
  String selectedOrder = 'desc';
  String selectedFilter = 'created_at';
  // Pagination / infinite scroll state
  int currentPage = 1;
  int pageSize = 10;
  int totalPages = 1;
  int totalItems = 0;
  bool isLoadingMore = false;
  bool hasMore = true;
  late ScrollController _scrollController;
  // Search
  String searchQuery = '';
  Timer? _searchDebounce;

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
    // Debounce to avoid spamming API on fast typing
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      // Reset to first page and reload
      setState(() {
        currentPage = 1;
      });
      _loadProducts(reset: true);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = 200.0; // pixels from bottom to trigger load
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
  final result = await ProductController.getProducts(page: currentPage, size: pageSize, name: searchQuery);

      final List<ProductModel> fetched = (result['data'] as List<ProductModel>? ) ?? <ProductModel>[];
      final Map<String, dynamic> pagination = (result['pagination'] as Map<String, dynamic>?) ?? {};

      setState(() {
        products.addAll(fetched);
        totalItems = pagination['totalElements'] ?? totalItems;
        totalPages = pagination['totalPages'] ?? totalPages;
        // If pagination info absent, determine hasMore by whether we fetched a full page
        if (pagination.isNotEmpty) {
          hasMore = currentPage < (pagination['totalPages'] ?? currentPage);
        } else {
          hasMore = fetched.length >= pageSize;
        }
      });

      // Apply client-side sorting to the accumulated list (API doesn't support order/orderBy)
      _sortProducts();
    } catch (e) {
      print('Error fetching products: $e');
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
    // Sort locally without refetching — re-sort accumulated pages
    _sortProducts();
  }

  void _onSortChange(String order) {
    setState(() {
      selectedOrder = order.toLowerCase();
    });
    // Sort locally without refetching — re-sort accumulated pages
    _sortProducts();
  }

  // Sort products locally based on selectedFilter and selectedOrder.
  // This avoids re-calling the API when the user changes sort or filter in the UI.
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
            // status or any other string field
            cmp = a.status.toLowerCase().compareTo(b.status.toLowerCase());
            break;
        }
        return cmp * modifier;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          const SizedBox(height: 44),
          CustomSearchAppBar(
            hintText: 'Cari produk...',
            onChanged: _onSearchChanged,
            // menuItems: [
            //   AppBarMenuItem(
            //     icon: PhosphorIconsBold.usersThree,
            //     text: 'Management User',
            //     onTap: () => Navigator.pushNamed(context, AppRoutes.userList),
            //   ),
            //   // AppBarMenuItem(
            //   //   icon: PhosphorIconsBold.signOut,
            //   //   text: 'Logout',
            //   //   onTap: () => print('Logout pressed'),
            //   // ),
            // ],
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
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      itemCount: products.length + 1,
                      itemBuilder: (context, index) {
                        if (index < products.length) {
                          final p = products[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: ProductCard(
                              product: p,
                              onDeleted: () {
                                setState(() {
                                  products.removeWhere((e) => e.id == p.id);
                                });
                              },
                              onUpdated: (updated) {
                                // Requirement: reload page to show the latest data after edit/status change
                                _loadProducts(reset: true);
                              },
                            ),
                          );
                        }

                        // Footer item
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

                        // Default empty footer
                        return const SizedBox(height: 60);
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: WidgetFloatingButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductAddPage()),
          );
          if (result != null) {
            // reload list to reflect new product
            _loadProducts(reset: true);
          }
        },
      ),
    );
  }
}
