// ignore_for_file: avoid_print, library_private_types_in_public_api
import 'package:flutter/material.dart';
import 'package:product_management_application/widgets/users/carousel_slider.dart';
import 'package:product_management_application/widgets/users/custom_app_bar.dart';
import 'package:product_management_application/widgets/users/product_recommendation.dart';
import 'package:product_management_application/controllers/auth_controller.dart';
import 'package:product_management_application/controllers/product_controller.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/routes/app_routes.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class UsersHomePage extends StatefulWidget {
  const UsersHomePage({super.key});

  @override
  _UsersHomePageState createState() => _UsersHomePageState();
}

class _UsersHomePageState extends State<UsersHomePage> {
  UserModel? _user;
  List<ProductModel> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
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
      final result = await ProductController.getProducts(page: 1, size: 6);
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
      ),

      body: SingleChildScrollView(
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
              ProductRecommendation(products: _products),
          ],
        ),
      ),
    );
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
