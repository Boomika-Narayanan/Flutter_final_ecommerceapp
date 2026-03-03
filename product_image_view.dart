import 'package:flutter/material.dart';

import 'product_model.dart';

class ProductImageView extends StatelessWidget {
  const ProductImageView({
    super.key,
    required this.product,
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final Product product;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final imageUrl = (product.imageUrl ?? '').trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageUrl.isEmpty
          ? _fallbackImage(product, width, height)
          : Image.network(
              imageUrl,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _fallbackImage(product, width, height),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }
                return SizedBox(
                  width: width,
                  height: height,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
            ),
    );
  }
}

Widget _fallbackImage(Product product, double width, double height) {
  final category = (product.category ?? '').toLowerCase();
  IconData icon = Icons.inventory_2_outlined;

  if (category.contains('electronics')) {
    icon = Icons.devices_outlined;
  } else if (category.contains('fashion')) {
    icon = Icons.checkroom_outlined;
  } else if (category.contains('grocery')) {
    icon = Icons.local_grocery_store_outlined;
  } else if (category.contains('beauty')) {
    icon = Icons.spa_outlined;
  } else if (category.contains('sports')) {
    icon = Icons.sports_soccer_outlined;
  } else if (category.contains('books')) {
    icon = Icons.menu_book_outlined;
  } else if (category.contains('home')) {
    icon = Icons.home_outlined;
  }

  return Container(
    width: width,
    height: height,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFE0F2F1), Color(0xFFE3F2FD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 30, color: Colors.blueGrey.shade700),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            product.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    ),
  );
}
