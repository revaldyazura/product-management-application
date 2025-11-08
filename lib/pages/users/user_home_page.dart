// ignore_for_file: avoid_print, library_private_types_in_public_api
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:product_management_application/widgets/users/carousel_slider.dart';
import 'package:product_management_application/widgets/users/custom_app_bar.dart';
import 'package:product_management_application/widgets/users/product_recommendation.dart';
import 'package:product_management_application/controllers/auth_controller.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/routes/app_routes.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:product_management_application/pages/users/user_product_detail_page.dart';

class UsersHomePage extends StatefulWidget {
  const UsersHomePage({super.key});

  @override
  _UsersHomePageState createState() => _UsersHomePageState();
}

class _UsersHomePageState extends State<UsersHomePage> {
  UserModel? _user;
  List<ProductModel> _products = [];
  bool _loading = true;
  // Autocomplete search state
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  List<ProductModel> _suggestions = [];
  // Overlay/focus/link for floating suggestions
  final LayerLink _layerLink = LayerLink();
  final FocusNode _searchFocusNode = FocusNode();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        _removeOverlay();
      }
    });
  }

  Future<void> _loadData() async {
    try {
      // Try to get current user from backend via AuthController
      final auth = AuthController();
      final me = await auth.getMe();
      setState(() {
        _user = UserModel.fromJson(me);
      });
    } catch (e) {
      // ignore errors here; show defaults
      print('Unable to load user: $e');
    }

    try {
      final result = await ProductController.getProducts(page: 1, size: 6, status: 'active');
      final List<ProductModel> fetched = List<ProductModel>.from(result['data'] as List<dynamic>);
      setState(() {
        _products = fetched;
      });
    } catch (e) {
      print('Unable to load products: $e');
    }

    setState(() {
      _loading = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        name: _user?.name ?? 'Stranger.',
        imageUrl: _user?.avatar.isNotEmpty == true
            ? _user!.avatar
            : 'https://placehold.co/40x40/E6E6FA/000000?text=S',
        onAvatarTap: () => _showAvatarMenu(context),
        searchController: _searchController,
        onSearchChanged: _onSearchChanged,
        focusNode: _searchFocusNode,
        layerLink: _layerLink,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: 260, child: const FurnitureCarousel()),
              // If still loading, show a small progress indicator in place of recommendations
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                ProductRecommendation(products: _products, users: _user != null ? [_user!] : []),
            ],
          ),
        ),
      ),
    );
  }

  void _onSearchChanged(String q) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () async {
      final query = q.trim();
      if (query.isEmpty) {
        setState(() => _suggestions = []);
        _removeOverlay();
        return;
      }

      try {
        final result = await ProductController.getProducts(page: 1, size: 6, name: query, status: 'active');
        final List<ProductModel> fetched = List<ProductModel>.from(result['data'] as List<dynamic>);
        setState(() {
          _suggestions = fetched;
        });
        _showOverlay();
      } catch (e) {
        // ignore errors silently for autocomplete
        // print('Autocomplete fetch error: $e');
        setState(() => _suggestions = []);
        _showOverlay();
      }
    });
  }

  void _showOverlay() {
    // remove previous
    _removeOverlay();
  final overlay = Overlay.of(context);

    _overlayEntry = OverlayEntry(builder: (context) {
      final mq = MediaQuery.of(context);
      final width = mq.size.width - 32; // align with padding used in app bar
      return CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 60),
        child: Material(
          color: Colors.white,
          elevation: 6,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 200, minWidth: width, maxWidth: width),
            child: _buildSuggestionList(),
          ),
        ),
      );
    });

    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildSuggestionList() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty && _suggestions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Text('No results found', style: TextStyle(color: Colors.black54)),
      );
    }

    return Container(
      color: Colors.white,
      child: ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
        final p = _suggestions[index];
          return ListTile(
            tileColor: Colors.white,
            leading: SizedBox(
              width: 48,
              height: 48,
              child: p.image.isNotEmpty
                  ? Image.network('http://10.0.2.2:8000${p.image}', fit: BoxFit.cover)
                  : Image.asset('assets/images/no_img_available.jpg', fit: BoxFit.cover),
            ),
            title: _buildHighlightedText(p.name, query),
            subtitle: Text('Rp${p.price.toStringAsFixed(0)}', style: const TextStyle(color: Colors.orange)),
            onTap: () {
              // Clear suggestions and navigate
              _removeOverlay();
              setState(() {
                _suggestions = [];
                _searchController.text = p.name;
              });
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductDetailPage(product: p)),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHighlightedText(String text, String query) {
    if (query.isEmpty) return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
    final lcText = text.toLowerCase();
    final lcQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;
    while (true) {
      final idx = lcText.indexOf(lcQuery, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx)));
      spans.add(TextSpan(
        text: text.substring(idx, idx + lcQuery.length),
        style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.blue),
      ));
      start = idx + lcQuery.length;
    }
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(style: const TextStyle(color: Colors.black, fontSize: 14), children: spans),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _removeOverlay();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _showAvatarMenu(BuildContext context) {
    final roles = _user?.roles ?? [];

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (roles.contains('admin'))
                ListTile(
                  leading: const Icon(PhosphorIconsBold.usersThree),
                  title: const Text('Management User'),
                  onTap: () {
                    Navigator.pop(ctx);
                    // navigate to admin product list
                    Navigator.pushNamed(context, AppRoutes.userList);
                  },
                ),
              ListTile(
                leading: const Icon(PhosphorIconsBold.signOut),
                title: const Text('Logout'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await AuthController().logout();
                  // After logout, navigate to login and clear history
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
