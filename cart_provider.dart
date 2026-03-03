import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../products/product_model.dart';

final cartProvider = StateNotifierProvider<CartNotifier, List<Product>>(
  (ref) => CartNotifier(),
);

class CartNotifier extends StateNotifier<List<Product>> {
  CartNotifier() : super([]);

  void add(Product p) {
    state = [...state, p];
  }

  void remove(Product p) {
    final index = state.indexWhere((e) => e.id == p.id);
    if (index == -1) {
      return;
    }

    final updated = [...state];
    updated.removeAt(index);
    state = updated;
  }

  void clear() {
    state = [];
  }
}

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).length;
});

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<double>(0, (sum, item) => sum + item.price);
});
