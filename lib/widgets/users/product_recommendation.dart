import 'package:flutter/material.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/pages/users/user_product_list_page.dart';
import 'package:product_management_application/widgets/users/product_card.dart';

class ProductRecommendation extends StatefulWidget {
  final List<ProductModel> products;
  final List<UserModel> users;

  ProductRecommendation({super.key, this.products = const [], this.users = const []});

  @override
  State<ProductRecommendation> createState() => _ProductRecommendationState();
}

class _ProductRecommendationState extends State<ProductRecommendation> {
  List<ProductModel> get products => widget.products;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rekomendasi',
                  style: TextStyle(
                    color: Color(0xFF050506),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Produk - produk pilihan terbaik dari kami',
                  style: TextStyle(
                    color: Color(0xFF5B5C63),
                    fontSize: 12,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),

          GridView.builder(
            padding: const EdgeInsets.all(16),
            // show up to 6 products; fall back to 6 dummy products if none provided
            itemCount: products.isNotEmpty ? (products.length >= 6 ? 6 : products.length) : 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.65,
            ),
            itemBuilder: (context, index) {
              final ProductModel product;
              if (products.isNotEmpty) {
                product = products[index];
              } else {
                // build a lightweight dummy product for UI preview
                product = ProductModel(
                  id: 'dummy_$index',
                  image: '',
                  name: index % 2 == 0 ? 'Meja Makan Kayu Jati' : 'Sofa Minimalis - 3 Dudukan',
                  category: 'Furniture',
                  stock: 10,
                  lowStock: 1,
                  price: index % 2 == 0 ? 3400000.0 : 5000000.0,
                  status: 'aktif',
                  description: 'Produk contoh untuk tampilan',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
              }

              return ProductCard(product: product);
            },
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                side: const BorderSide(color: Color(0xFFE7EAEF)),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductListPage(users: widget.users)),
                );
              },
              child: const Text(
                'Lihat Semua Produk',
                style: TextStyle(
                  color: Color(0xFF020C1F),
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
