import 'package:flutter/material.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/pages/users/user_product_detail_page.dart';
import 'package:product_management_application/widgets/users/product_card.dart';

class AllProduct extends StatelessWidget {
  final List<ProductModel> products;

  AllProduct({super.key, this.products = const []});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.65,
          ),
          itemBuilder: (context, index) {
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
              child: ProductCard(product: product),
            );
          },
        ),
      ),
    );
  }
}
