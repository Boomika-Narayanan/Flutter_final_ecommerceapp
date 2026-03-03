import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../admin/admin_data.dart';
import '../cart/cart_provider.dart';
import 'product_image_view.dart';
import 'product_model.dart';
import 'product_seed_data.dart';

class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key});

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  static const _cartLogoUrl =
      'https://img.icons8.com/color/96/shopping-cart--v1.png';
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartItemCountProvider);
    final adminAddedProducts = ref.watch(adminAddedProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'AI Assistant',
            onPressed: () => context.push('/ai-assistant'),
            icon: const Icon(Icons.auto_awesome),
          ),
          IconButton(
            tooltip: 'Go to cart',
            onPressed: () => context.go('/cart'),
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: Image.network(
                _cartLogoUrl,
                width: 24,
                height: 24,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.shopping_cart_outlined);
                },
              ),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              ref.read(currentUserProvider.notifier).state = null;
              ref.read(cartProvider.notifier).clear();
              context.go('/');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('products')
            .stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final dbProducts = snapshot.data!.map(Product.fromJson).toList();
          final mergedProducts =
              _mergedProducts(dbProducts, adminAddedProducts);
          final categories = _categoriesFrom(mergedProducts);
          final visibleProducts = _filteredProducts(mergedProducts);

          if (visibleProducts.isEmpty) {
            return const Center(
              child: Text('No products match your search/filter'),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search products',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final selected = category == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _selectedCategory = category);
                        },
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: visibleProducts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = visibleProducts[index];
                    final rating = defaultRatingFor(product);

                    return Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProductImageView(
                              product: product,
                              width: 90,
                              height: 90,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rs ${product.price.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _StarRating(rating: rating),
                                  if ((product.category ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      product.category!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.black54),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          context.push('/product',
                                              extra: product);
                                        },
                                        icon: const Icon(
                                            Icons.visibility_outlined),
                                        label: const Text('View'),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          ref
                                              .read(cartProvider.notifier)
                                              .add(product);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${product.name} added to cart',
                                              ),
                                            ),
                                          );
                                        },
                                        icon:
                                            const Icon(Icons.add_shopping_cart),
                                        label: const Text('Add to Cart'),
                                      ),
                                      FilledButton.tonal(
                                        onPressed: () {
                                          context.push(
                                            '/checkout',
                                            extra: {
                                              'items': [product],
                                              'fromCart': false,
                                            },
                                          );
                                        },
                                        child: const Text('Buy Now'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          context.push(
                                            '/ai-assistant',
                                            extra: product,
                                          );
                                        },
                                        icon: const Icon(
                                            Icons.smart_toy_outlined),
                                        label: const Text('Ask AI'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Product> _mergedProducts(
    List<Product> dbProducts,
    List<Product> adminAddedProducts,
  ) {
    final byId = <int, Product>{};
    for (final product in dbProducts) {
      byId[product.id] = enrichProduct(product);
    }
    for (final product in adminAddedProducts) {
      byId[product.id] = enrichProduct(product);
    }
    for (final product in seedProducts) {
      byId.putIfAbsent(product.id, () => enrichProduct(product));
    }
    final merged = byId.values.toList();
    merged.sort((a, b) => a.id.compareTo(b.id));
    return merged;
  }

  List<String> _categoriesFrom(List<Product> products) {
    final set = <String>{};
    for (final p in products) {
      final category = (p.category ?? '').trim();
      if (category.isNotEmpty) {
        set.add(category);
      }
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  List<Product> _filteredProducts(List<Product> products) {
    final query = _searchController.text.trim().toLowerCase();
    return products.where((p) {
      final matchesCategory = _selectedCategory == 'All' ||
          (p.category ?? '').toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          (p.category ?? '').toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    return Row(
      children: [
        ...List.generate(5, (index) {
          if (index < fullStars) {
            return const Icon(Icons.star, size: 16, color: Colors.amber);
          }
          if (index == fullStars && hasHalfStar) {
            return const Icon(Icons.star_half, size: 16, color: Colors.amber);
          }
          return const Icon(Icons.star_border, size: 16, color: Colors.amber);
        }),
        const SizedBox(width: 6),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
