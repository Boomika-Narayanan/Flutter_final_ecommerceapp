import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../admin/admin_data.dart';
import 'cart_provider.dart';
import '../products/product_model.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});
  static const _cartLogoUrl =
      'https://img.icons8.com/color/96/shopping-cart--v1.png';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final grouped = <int, _CartGroup>{};
    for (final item in items) {
      grouped.update(
        item.id,
        (value) => _CartGroup(
          product: value.product,
          quantity: value.quantity + 1,
        ),
        ifAbsent: () => _CartGroup(product: item, quantity: 1),
      );
    }
    final groups = grouped.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.network(
              _cartLogoUrl,
              width: 24,
              height: 24,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.shopping_cart_outlined);
              },
            ),
            const SizedBox(width: 8),
            const Text('Cart'),
          ],
        ),
        actions: [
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
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Cart is empty'),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () => context.go('/home'),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      final item = group.product;
                      return ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                          'Rs ${item.price.toStringAsFixed(2)} x ${group.quantity}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            ref.read(cartProvider.notifier).remove(item);
                          },
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total: Rs ${total.toStringAsFixed(2)}',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.go('/home'),
                              child: const Text('Continue Shopping'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                context.push(
                                  '/checkout',
                                  extra: {'items': items, 'fromCart': true},
                                );
                              },
                              child: const Text('Proceed to Pay'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartGroup {
  const _CartGroup({required this.product, required this.quantity});

  final Product product;
  final int quantity;
}
