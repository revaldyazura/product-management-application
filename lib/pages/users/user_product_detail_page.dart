import 'package:flutter/material.dart';
import 'package:product_management_application/models/product_model.dart';
import 'package:product_management_application/widgets/product/product_carousel.dart';
import 'package:product_management_application/widgets/product/product_description.dart';
import 'package:product_management_application/widgets/product/product_detail_info.dart';
import 'package:product_management_application/widgets/product/product_footer.dart';
import 'package:product_management_application/widgets/product/product_shipping.dart';

class ProductDetailPage extends StatelessWidget {
  final ProductModel product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          'Detail Produk',
          style: const TextStyle(
            color: Colors.black,
            fontFamily: "Inter",
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carousel produk (gambar utama)
            ProductCarousel(
              imageUrl: product.image.isNotEmpty
                  ? product.image
                  : 'https://via.placeholder.com/300',
            ),

            ProductDetailInfo(
              name: product.name,
              rating: '4.5',
              soldCount: '0',
              // category: product.category,
              // status: product.status,
            ),

            const SizedBox(height: 8),
            const ProductShipping(),
            const SizedBox(height: 8),

            ProductDescription(
              description: product.description.isNotEmpty
                  ? product.description
                  : 'Tidak ada deskripsi produk.',
            ),
          ],
        ),
      ),

      bottomNavigationBar: ProductFooter(
        price: 'Rp ${product.price}',
        discount: null,
      ),
    );
  }
}
