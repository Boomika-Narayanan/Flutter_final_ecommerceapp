import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../cart/cart_provider.dart';
import 'product_image_view.dart';
import 'product_model.dart';
import 'product_seed_data.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rating = defaultRatingFor(product);
    final reviews = _reviewsFor(product);

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProductImageView(
            product: enrichProduct(product),
            width: double.infinity,
            height: 220,
            borderRadius: 16,
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          _StarRating(rating: rating, size: 20),
          const SizedBox(height: 8),
          Text(
            'Rs ${product.price.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.teal,
                  fontWeight: FontWeight.w700,
                ),
          ),
          if ((product.category ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Category: ${product.category}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.black54),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Reviews',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          ...reviews.map(
            (review) => Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.author,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                        _StarRating(rating: review.rating, size: 16),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(review.comment),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              ref.read(cartProvider.notifier).add(product);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} added to cart')),
              );
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Add to Cart'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonal(
            onPressed: () {
              context.push(
                '/checkout',
                extra: {
                  'items': [product],
                  'fromCart': false
                },
              );
            },
            child: const Text('Buy Now'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              context.push('/ai-assistant', extra: product);
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Ask AI Suggestion'),
          ),
        ],
      ),
    );
  }
}

class _Review {
  const _Review({
    required this.author,
    required this.comment,
    required this.rating,
  });

  final String author;
  final String comment;
  final double rating;
}

List<_Review> _reviewsFor(Product product) {
  final category = (product.category ?? '').toLowerCase();
  final comments = _commentsByCategory(category);
  const names = [
    'Aarav Sharma',
    'Isha Patel',
    'Rohan Gupta',
    'Neha Verma',
    'Vikram Rao',
    'Meera Iyer',
    'Aditya Nair',
    'Priya Singh',
    'Kunal Mehta',
    'Ananya Das',
    'Rahul Jain',
    'Sneha Kulkarni',
    'Arjun Kapoor',
    'Kavya Menon',
    'Siddharth Roy',
  ];
  final base = product.id % 2 == 0 ? 4.0 : 4.2;
  return List<_Review>.generate(5, (index) {
    final rating = (base + (index.isEven ? 0.8 : 0.3)).clamp(3.8, 5.0);
    final nameIndex = (product.id + (index * 3)) % names.length;
    return _Review(
      author: names[nameIndex],
      comment: comments[index % comments.length],
      rating: rating.toDouble(),
    );
  });
}

List<String> _commentsByCategory(String category) {
  if (category.contains('electronics')) {
    return const [
      'Build quality is excellent and performance is smooth.',
      'Battery life is good for daily use.',
      'Looks premium and works exactly as expected.',
      'Value for money compared to similar products.',
      'Packaging was secure and delivery was quick.',
    ];
  }
  if (category.contains('fashion')) {
    return const [
      'Material quality feels premium and comfortable.',
      'Fits perfectly and color is as shown in photos.',
      'Great stitching and finish for this price.',
      'Very stylish and easy to pair with outfits.',
      'Good value and true to size.',
    ];
  }
  if (category.contains('grocery')) {
    return const [
      'Fresh quality and great taste.',
      'Packaging was hygienic and sealed well.',
      'Portion and quality are worth the price.',
      'Will order again for regular use.',
      'Product matched description exactly.',
    ];
  }
  return const [
    'Excellent product, highly recommended.',
    'Quality exceeded my expectations.',
    'Very useful and easy to use.',
    'Good finishing and reliable performance.',
    'Satisfied with the purchase overall.',
  ];
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.rating, required this.size});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (index) {
          if (index < fullStars) {
            return Icon(Icons.star, size: size, color: Colors.amber);
          }
          if (index == fullStars && hasHalfStar) {
            return Icon(Icons.star_half, size: size, color: Colors.amber);
          }
          return Icon(Icons.star_border, size: size, color: Colors.amber);
        }),
        const SizedBox(width: 6),
        Text(rating.toStringAsFixed(1)),
      ],
    );
  }
}
